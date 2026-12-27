#!/usr/bin/env python3
"""
Live TN3270 end-to-end test suite for MVS Trader on VM/370 CE (127.0.0.1:3270).
Zero external dependencies (pure Python stdlib socket + cp037).

Tests READCARD, TRDRTICK, TRTITLE, registration, TRSTAT, Help, Port, Casino,
Planet, Bank, Shipyard, FIND, RADAR, WHO, Scanner, Galaxy Hub, Quick Buy,
Movement, Autopilot, & Clean Exit.

Usage:
  python vm370/tools/test_vm370.py [--host 127.0.0.1] [--port 3270] [--readcard]
"""

import argparse
import socket
import sys
import time

# Telnet constants
IAC = 255
DONT = 254
DO = 253
WONT = 252
WILL = 251
SB = 250
SE = 240
EOR = 239

OPT_BINARY = 0
OPT_TTYPE = 24
OPT_EOR = 25

# 3270 AIDs
AID_ENTER = 0x7D
AID_CLEAR = 0x6D
AID_PF1 = 0xF1
AID_PF3 = 0xF3
AID_PF7 = 0xF7
AID_PF8 = 0xF8

ADDR_TABLE = bytes([
    0x40, 0xC1, 0xC2, 0xC3, 0xC4, 0xC5, 0xC6, 0xC7,
    0xC8, 0xC9, 0x4A, 0x4B, 0x4C, 0x4D, 0x4E, 0x4F,
    0x50, 0xD1, 0xD2, 0xD3, 0xD4, 0xD5, 0xD6, 0xD7,
    0xD8, 0xD9, 0x5A, 0x5B, 0x5C, 0x5D, 0x5E, 0x5F,
    0x60, 0x61, 0xE2, 0xE3, 0xE4, 0xE5, 0xE6, 0xE7,
    0xE8, 0xE9, 0x6A, 0x6B, 0x6C, 0x6D, 0x6E, 0x6F,
    0xF0, 0xF1, 0xF2, 0xF3, 0xF4, 0xF5, 0xF6, 0xF7,
    0xF8, 0xF9, 0x7A, 0x7B, 0x7C, 0x7D, 0x7E, 0x7F,
])


def decode_addr(b1: int, b2: int) -> int:
    if (b1 & 0xC0) == 0x00:
        return ((b1 & 0x3F) << 8) | b2
    return ((b1 & 0x3F) << 6) | (b2 & 0x3F)


def encode_addr(addr: int) -> bytes:
    if addr < 4096:
        return bytes([ADDR_TABLE[(addr >> 6) & 0x3F], ADDR_TABLE[addr & 0x3F]])
    return bytes([(addr >> 8) & 0x3F, addr & 0xFF])


class TN3270Client:
    def __init__(self, host: str, port: int = 3270, model: str = "IBM-3278-2", rows: int = 24, cols: int = 80):
        self.host = host
        self.port = port
        self.model = model
        self.rows = rows
        self.cols = cols
        self.size = rows * cols
        self.buf = bytearray(b"\x00" * self.size)
        self.fields: dict[int, int] = {}
        self.cursor = 0
        self.sock: socket.socket | None = None
        self._rx = bytearray()

    def connect(self, timeout: float = 15.0) -> None:
        self.sock = socket.create_connection((self.host, self.port), timeout=timeout)
        self.sock.settimeout(2.0)
        self.wait_screen(timeout=8.0)

    def close(self) -> None:
        if self.sock:
            try:
                self.sock.close()
            except OSError:
                pass
            self.sock = None

    def _send_raw(self, data: bytes) -> None:
        assert self.sock is not None
        self.sock.sendall(data)

    def _handle_telnet(self) -> list[bytes]:
        records: list[bytes] = []
        rec = bytearray()
        i = 0
        n = len(self._rx)
        consumed = 0

        while i < n:
            b = self._rx[i]
            if b == IAC:
                if i + 1 >= n:
                    break
                cmd = self._rx[i + 1]
                if cmd == IAC:
                    rec.append(0xFF)
                    i += 2
                    continue
                if cmd == EOR:
                    records.append(bytes(rec))
                    rec.clear()
                    i += 2
                    consumed = i
                    continue
                if cmd in (DO, DONT, WILL, WONT):
                    if i + 2 >= n:
                        break
                    opt = self._rx[i + 2]
                    if cmd == DO:
                        if opt in (OPT_BINARY, OPT_TTYPE, OPT_EOR):
                            self._send_raw(bytes([IAC, WILL, opt]))
                        else:
                            self._send_raw(bytes([IAC, WONT, opt]))
                    elif cmd == WILL:
                        if opt in (OPT_BINARY, OPT_EOR):
                            self._send_raw(bytes([IAC, DO, opt]))
                        else:
                            self._send_raw(bytes([IAC, DONT, opt]))
                    i += 3
                    consumed = i
                    continue
                if cmd == SB:
                    se_pos = -1
                    j = i + 2
                    while j + 1 < n:
                        if self._rx[j] == IAC and self._rx[j + 1] == SE:
                            se_pos = j
                            break
                        j += 1
                    if se_pos == -1:
                        break
                    sub = self._rx[i + 2 : se_pos]
                    if len(sub) >= 2 and sub[0] == OPT_TTYPE and sub[1] == 1:
                        resp = bytes([IAC, SB, OPT_TTYPE, 0]) + self.model.encode("ascii") + bytes([IAC, SE])
                        self._send_raw(resp)
                    i = se_pos + 2
                    consumed = i
                    continue
                i += 2
                consumed = i
            else:
                rec.append(b)
                i += 1

        if records:
            del self._rx[:consumed]
        elif consumed > 0 and not rec:
            del self._rx[:consumed]
        return records

    def _apply_3270(self, rec: bytes) -> None:
        if not rec:
            return
        cmd = rec[0]
        if cmd in (0xF5, 0x05):  # Erase/Write
            self.rows = 24
            self.size = self.rows * self.cols
            self.buf = bytearray(b"\x00" * self.size)
            self.fields.clear()
            self.cursor = 0
        elif cmd in (0x7E, 0x0D):  # Erase/Write Alternate
            self.rows = 43 if "4" in self.model else 24
            self.size = self.rows * self.cols
            self.buf = bytearray(b"\x00" * self.size)
            self.fields.clear()
            self.cursor = 0
        elif cmd not in (0xF1, 0x01):  # Write
            return

        pos = 0
        i = 2
        n = len(rec)
        while i < n:
            b = rec[i]
            if b == 0x11 and i + 2 < n:  # SBA
                pos = decode_addr(rec[i + 1], rec[i + 2]) % self.size
                i += 3
            elif b == 0x1D and i + 1 < n:  # SF
                self.fields[pos] = rec[i + 1]
                self.buf[pos] = 0x00
                pos = (pos + 1) % self.size
                i += 2
            elif b == 0x29 and i + 1 < n:  # SFE
                cnt = rec[i + 1]
                attr = 0x00
                for k in range(cnt):
                    idx = i + 2 + k * 2
                    if idx + 1 < n and rec[idx] == 0xC0:
                        attr = rec[idx + 1]
                self.fields[pos] = attr
                self.buf[pos] = 0x00
                pos = (pos + 1) % self.size
                i += 2 + cnt * 2
            elif b == 0x28 and i + 2 < n:  # SA
                i += 3
            elif b == 0x2C and i + 1 < n:  # MF
                cnt = rec[i + 1]
                i += 2 + cnt * 2
            elif b == 0x13:  # IC
                self.cursor = pos
                i += 1
            elif b == 0x3C and i + 3 < n:  # RA
                stop = decode_addr(rec[i + 1], rec[i + 2]) % self.size
                if rec[i + 3] == 0x08 and i + 4 < n:
                    ch = rec[i + 4]
                    i += 5
                else:
                    ch = rec[i + 3]
                    i += 4
                steps = 0
                while steps < self.size:
                    self.buf[pos] = ch
                    pos = (pos + 1) % self.size
                    steps += 1
                    if pos == stop:
                        break
            elif b == 0x12 and i + 2 < n:  # EUA
                pos = decode_addr(rec[i + 1], rec[i + 2]) % self.size
                i += 3
            elif b == 0x08 and i + 1 < n:  # GE
                self.buf[pos] = rec[i + 1]
                pos = (pos + 1) % self.size
                i += 2
            elif b == 0x05:  # PT
                i += 1
            else:
                self.buf[pos] = b
                pos = (pos + 1) % self.size
                i += 1

    def wait_screen(self, timeout: float = 5.0, settle: float = 0.35) -> str:
        assert self.sock is not None
        end = time.time() + timeout
        got_any = False
        while time.time() < end:
            self.sock.settimeout(settle if got_any else min(1.0, max(0.1, end - time.time())))
            try:
                chunk = self.sock.recv(8192)
                if not chunk:
                    break
                self._rx.extend(chunk)
                recs = self._handle_telnet()
                for r in recs:
                    self._apply_3270(r)
                    got_any = True
            except socket.timeout:
                if got_any:
                    break
        return self.screen_text()

    def screen_lines(self) -> list[str]:
        lines = []
        for r in range(self.rows):
            row_bytes = self.buf[r * self.cols : (r + 1) * self.cols]
            s = row_bytes.decode("cp037", errors="replace")
            s = "".join(ch if 32 <= ord(ch) <= 126 else " " for ch in s)
            lines.append(s)
        return lines

    def screen_text(self) -> str:
        return "\n".join(line.rstrip() for line in self.screen_lines())

    def unprotected_fields(self) -> list[int]:
        out = []
        for attr_pos in sorted(self.fields.keys()):
            attr = self.fields[attr_pos]
            if (attr & 0x20) == 0:
                out.append((attr_pos + 1) % self.size)
        return out

    def _read_field_bytes(self, attr_pos: int, sorted_attrs: list[int]) -> bytes:
        start = (attr_pos + 1) % self.size
        idx = sorted_attrs.index(attr_pos)
        end = sorted_attrs[(idx + 1) % len(sorted_attrs)]
        out = bytearray()
        p = start
        steps = 0
        while p != end and steps < self.size:
            b = self.buf[p]
            if b != 0x00:
                out.append(b)
            p = (p + 1) % self.size
            steps += 1
        return bytes(out).rstrip(b"\x40")

    def send_aid(self, aid: int, field_writes: list[tuple[int, str]] | None = None, wait: float = 5.0) -> str:
        pkt = bytearray([aid])
        if aid != AID_CLEAR:
            writes_map: dict[int, bytes] = {}
            sorted_attrs = sorted(self.fields.keys())
            for ap in sorted_attrs:
                attr = self.fields[ap]
                if (attr & 0x20) == 0 and (attr & 0x01) != 0:
                    fstart = (ap + 1) % self.size
                    writes_map[fstart] = self._read_field_bytes(ap, sorted_attrs)
            if field_writes:
                for addr, text in field_writes:
                    writes_map[addr] = text.encode("cp037", errors="replace")

            cur = field_writes[0][0] if field_writes else self.cursor
            pkt.extend(encode_addr(cur))
            for addr in sorted(writes_map.keys()):
                pkt.append(0x11)
                pkt.extend(encode_addr(addr))
                pkt.extend(writes_map[addr])
        escaped = bytearray()
        for b in pkt:
            escaped.append(b)
            if b == 0xFF:
                escaped.append(0xFF)
        escaped.extend([IAC, EOR])
        self._send_raw(bytes(escaped))
        return self.wait_screen(timeout=wait)

    def send_input(self, text: str, field_index: int | None = None, aid: int = AID_ENTER, wait: float = 6.0) -> str:
        if field_index is not None:
            flds = self.unprotected_fields()
            addr = flds[field_index] if (flds and field_index < len(flds)) else self.cursor
        else:
            addr = self.cursor
        return self.send_aid(aid, [(addr, text)], wait=wait)

    def send_enter(self, wait: float = 6.0) -> str:
        return self.send_aid(AID_ENTER, None, wait=wait)

    def send_pf(self, pf: int, wait: float = 6.0) -> str:
        aid_map = {1: AID_PF1, 3: AID_PF3, 7: AID_PF7, 8: AID_PF8}
        return self.send_aid(aid_map[pf], None, wait=wait)


def main() -> int:
    ap = argparse.ArgumentParser(description="Live TN3270 test suite for MVS Trader on VM/370 CE")
    ap.add_argument("--host", default="127.0.0.1")
    ap.add_argument("--port", type=int, default=3270)
    ap.add_argument("--user", default="CMSUSER")
    ap.add_argument("--password", default="CMSUSER")
    ap.add_argument("--readcard", action="store_true")
    ap.add_argument("--uniinit", action="store_true")
    args = ap.parse_args()

    c = TN3270Client(args.host, args.port, model="IBM-3278-2", rows=24, cols=80)
    c.connect()
    s = c.screen_text()

    def cms(cmd: str, w: float = 4.0) -> str:
        flds = c.unprotected_fields()
        addr = flds[-1] if flds else c.cursor
        res = c.send_aid(AID_ENTER, [(addr, cmd)], wait=w)
        if "MORE..." in res.upper():
            res = c.send_aid(AID_CLEAR, None, wait=1.5)
        return res

    # Robust VM/370 logon until CMS 'Ready;' or 'Ready(...);' prompt
    for _ in range(8):
        if "READY;" in s.upper() or "READY(" in s.upper():
            break
        if "RECONNECTED" in s.upper() or "?CP:" in s.upper():
            s = cms("I CMS", w=4.0)
        elif "ENTER PASSWORD" in s.upper():
            s = cms(args.password, w=4.0)
        elif "MORE..." in s.upper():
            s = c.send_aid(AID_CLEAR, None, wait=1.5)
        elif "VM/370 ONLINE" in s.upper():
            s = c.send_enter(wait=2.0)
            s = cms(f"L {args.user}", w=3.0)
        else:
            s = cms(f"L {args.user}", w=3.0)

    if "READY;" not in s.upper() and "READY(" not in s.upper():
        print("[FAIL] Could not reach CMS Ready; prompt:", s[:200])
        c.close()
        return 1

    if args.readcard:
        s = cms("READCARD * * A", w=6.0)
        print("READCARD:", ":READ TRENV" in s or "Ready;" in s)

    if args.uniinit:
        print("Running full 350x350 (122,500 sectors) UNIINIT ...")
        t0 = time.time()
        s = cms("UNIINIT", w=15.0)
        for _ in range(60):
            if "BIG BANG COMPLETE" in s.upper() or "+++" in s:
                break
            if "MORE..." in s.upper():
                s = c.send_aid(AID_CLEAR, None, wait=5.0)
            else:
                s = c.wait_screen(timeout=8.0)
        dt = time.time() - t0
        bb_ok = "BIG BANG COMPLETE" in s.upper()
        print(f"[{'PASS' if bb_ok else 'FAIL'}] UNIINIT (350x350 = 122,500 sectors) in {dt:.1f}s")
        for l in s.splitlines():
            if "BIG BANG" in l.upper() or "SECTORS:" in l.upper():
                print("   |", l.strip())
        if "MORE..." in s.upper():
            s = c.send_aid(AID_CLEAR, None, wait=2.0)

    s = cms("TRDRTICK", w=5.0)
    for _ in range(15):
        if "TRD002I" in s or "Ready(" in s or "+++" in s:
            break
        s = c.wait_screen(timeout=2.0)
    tick_ok = "TRD002I" in s
    print(f"[{'PASS' if tick_ok else 'FAIL'}] TRDRTICK:", next((l.strip() for l in s.splitlines() if "TRD002I" in l), "NO TRD002I"))
    if not tick_ok:
        for l in s.splitlines():
            if l.strip():
                print("   |", l)

    s = cms("TRADER", w=6.0)
    title_ok = ("SCOTTJ" in s.upper() or "V M" in s.upper() or "BEGIN" in s.upper())
    print(f"[{'PASS' if title_ok else 'FAIL'}] TRTITLE (Keldin 3270 Title)")
    if not title_ok:
        for l in s.splitlines()[:12]:
            if l.strip():
                print("   |", l)

    s = c.send_enter(wait=5.0)
    if "REGISTRATION" in s.upper() or "CAPTAIN NAME" in s.upper():
        print("[PASS] New Captain Registration screen")
        s = c.send_enter(wait=5.0)

    passed = 0
    total = 0

    def check(tag: str, scr: str, must_have: str) -> None:
        nonlocal passed, total
        total += 1
        ok = (must_have.upper() in scr.upper() and "+++" not in scr and "IRX" not in scr.upper())
        if ok:
            passed += 1
        top = next((l.strip() for l in scr.splitlines() if l.strip()), "EMPTY")
        print(f"[{'PASS' if ok else 'FAIL'}] {tag}: {top[:68]}")
        if not ok:
            for l in scr.splitlines()[:14]:
                if l.strip():
                    print("   |", l)

    check("Ship Status (Sol)", s, "SHIP STATUS")

    tests = [
        ("PF1 Help", ("PF", 1), "HELP", 3),
        ("Port (TRPORT)", ("CMD", "P"), "PORT TRADING TERMINAL", 3),
        ("Sol Casino (GAMBLE)", ("CMD", "GAMBLE"), "CASINO", 3),
        ("Planet Earth (L)", ("CMD", "L"), "PLANET SURFACE", 3),
        ("Galactic Bank (B)", ("CMD", "B"), "GALACTIC CENTRAL BANK", 3),
        ("Shipyard (SHIP)", ("CMD", "SHIP"), "SHIPYARD", 3),
        ("FIND Ports", ("CMD", "FIND"), "FIND NEARBY", 3),
        ("RADAR NPCs", ("CMD", "RADAR"), "RADAR", 3),
        ("WHO Roster", ("CMD", "WHO"), "CAPTAINS ROSTER", 3),
        ("Scanner (S)", ("CMD", "S"), "SECTOR SCANNER", 3),
        ("Galaxy Hub (GAL)", ("CMD", "GAL"), "GALACTIC COMMS", 3),
        ("Quick Buy (QB)", ("CMD", "QB"), "SHIP STATUS", 0),
        ("Move South (2)", ("CMD", "2"), "355", 0),
        ("Move North (8)", ("CMD", "8"), "SOL (SAFE)", 0),
        ("Autopilot (A 5000)", ("CMD", "A 5000"), "5000", 0),
        ("Autopilot Return (A 5)", ("CMD", "A 5"), "SOL (SAFE)", 0),
    ]
    for name, inp, expect, pf_after in tests:
        t0 = time.time()
        if inp[0] == "PF":
            s = c.send_pf(inp[1], wait=5.0)
        else:
            s = c.send_input(inp[1], wait=6.0)
        dt = time.time() - t0
        check(f"{name} ({dt:.2f}s)", s, expect)
        if pf_after:
            s = c.send_pf(pf_after, wait=5.0)

    s = c.send_pf(3, wait=5.0)
    check("Clean Exit (PF3)", s, "THANKS FOR PLAYING")
    cms("LOGOFF", w=2.0)
    c.close()

    print(f"\n=== VM/370 SUMMARY: {passed}/{total} game checks passed ===")
    return 0 if (passed == total and tick_ok and title_ok) else 1


if __name__ == "__main__":
    sys.exit(main())

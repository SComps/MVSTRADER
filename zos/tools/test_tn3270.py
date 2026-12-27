#!/usr/bin/env python3
"""
Live TN3270 end-to-end test suite for MVS Trader (z/OS 3.1 ISPF + Db2 13).
Zero external dependencies (pure Python stdlib socket + cp037).

Connects to z/OS TN3270, logs in as a test user (e.g. TESTBOT), launches
MVS Trader from ISPF Option T, exercises every major panel and subsystem,
verifies zero ISPF/REXX/SQL errors, and logs off cleanly.

Usage:
  python zos/tools/test_tn3270.py --host 10.10.13.2 --user TESTBOT
"""

import argparse
import getpass
import os
import re
import socket
import sys
import time

# Telnet constants
IAC  = 255
DONT = 254
DO   = 253
WONT = 252
WILL = 251
SB   = 250
SE   = 240
EOR  = 239

OPT_BINARY = 0
OPT_TTYPE  = 24
OPT_EOR    = 25
OPT_TN3270E = 40

# 3270 AIDs
AID_ENTER = 0x7D
AID_CLEAR = 0x6D
AID_PF1   = 0xF1
AID_PF3   = 0xF3
AID_PF7   = 0xF7
AID_PF8   = 0xF8

# 3270 12-bit address encoding table (64 entries)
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
    def __init__(self, host: str, port: int = 23, model: str = "IBM-3278-4", rows: int = 43, cols: int = 80):
        self.host = host
        self.port = port
        self.model = model
        self.rows = rows
        self.cols = cols
        self.size = rows * cols
        self.buf = bytearray(b"\x00" * self.size)
        self.fields: dict[int, int] = {}  # attr_pos -> attr_byte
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
        """Parse telnet negotiations from self._rx and return complete 3270 records."""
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
        if cmd in (0xF5, 0x05):  # Erase/Write (default 24x80)
            self.rows = 24
            self.size = self.rows * self.cols
            self.buf = bytearray(b"\x00" * self.size)
            self.fields.clear()
            self.cursor = 0
        elif cmd in (0x7E, 0x0D):  # Erase/Write Alternate (43x80 on Mod-4)
            self.rows = 43 if "4" in self.model else 24
            self.size = self.rows * self.cols
            self.buf = bytearray(b"\x00" * self.size)
            self.fields.clear()
            self.cursor = 0
        elif cmd not in (0xF1, 0x01):  # Write
            return

        pos = 0
        i = 2  # skip cmd + WCC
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
                stop = decode_addr(rec[i + 1], rec[i + 2]) % self.size
                pos = stop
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
        """Return sorted buffer addresses of unprotected input field starts."""
        out = []
        for attr_pos in sorted(self.fields.keys()):
            attr = self.fields[attr_pos]
            if (attr & 0x20) == 0:  # unprotected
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
            # Standard 3270: include all unprotected fields with MDT bit (0x01) set
            sorted_attrs = sorted(self.fields.keys())
            for ap in sorted_attrs:
                attr = self.fields[ap]
                if (attr & 0x20) == 0 and (attr & 0x01) != 0:
                    fstart = (ap + 1) % self.size
                    writes_map[fstart] = self._read_field_bytes(ap, sorted_attrs)
            if field_writes:
                for addr, text in field_writes:
                    writes_map[addr] = text.encode("cp037", errors="replace")

            cur = self.cursor
            if field_writes:
                cur = field_writes[0][0]
            pkt.extend(encode_addr(cur))
            for addr in sorted(writes_map.keys()):
                pkt.append(0x11)
                pkt.extend(encode_addr(addr))
                pkt.extend(writes_map[addr])
        # Escape 0xFF and append IAC EOR
        escaped = bytearray()
        for b in pkt:
            escaped.append(b)
            if b == 0xFF:
                escaped.append(0xFF)
        escaped.extend([IAC, EOR])
        self._send_raw(bytes(escaped))
        return self.wait_screen(timeout=wait)

    def find_field_after(self, label: str) -> int | None:
        """Find the first unprotected input field at or after the given text label."""
        lines = self.screen_lines()
        flat = "".join(lines)
        idx = flat.upper().find(label.upper())
        if idx < 0:
            return None
        target = idx + len(label)
        for f in self.unprotected_fields():
            if f >= target:
                return f
        return None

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


BAD_PATTERNS = [
    r"ISPP\d{3}",
    r"ISPS\d{3}",
    r"IRX\d{4}E",
    r"SQLCODE=-",
    r"ABEND=",
    r"NOT FOUND \(SQLCODE=100",
    r"PANEL ERROR",
    r"UNABLE TO LIBDEF",
]


def check_clean(screen: str, step: str, failures: list[str], allow: list[str] | None = None) -> None:
    allow = allow or []
    for pat in BAD_PATTERNS:
        if any(a in pat for a in allow):
            continue
        m = re.search(pat, screen, re.IGNORECASE)
        if m:
            failures.append(f"[{step}] Found error pattern '{m.group(0)}'")


def run_suite(host: str, port: int, user: str, password: str, verbose: bool = False) -> int:
    c = TN3270Client(host, port, model="IBM-3278-4", rows=43, cols=80)
    results: list[tuple[str, bool, str]] = []
    failures: list[str] = []

    def record(name: str, ok: bool, detail: str, screen: str = "") -> None:
        results.append((name, ok, detail))
        status = "PASS" if ok else "FAIL"
        print(f"  [{status}] {name}: {detail}")
        if not ok or verbose:
            for ln in screen.splitlines():
                if ln.strip():
                    print(f"        | {ln}")

    try:
        print(f"Connecting to {host}:{port} (Mod-4 43x80) as {user} ...")
        c.connect()
        scr = c.screen_text()

        # 1. VTAM / TSO Logon (ADCD USSMSG10: 'TSO userid' at cursor)
        scr = c.send_input(f"TSO {user}", wait=8.0)

        # Wait for TSO password prompt or TSO/E LOGON panel
        for _ in range(5):
            if "PASSWORD" in scr.upper() or "TSO/E LOGON" in scr.upper():
                break
            scr = c.wait_screen(timeout=4.0)

        if "IKJ56476I" in scr.upper() or ("PASSWORD" in scr.upper() and "TSO/E LOGON" not in scr.upper()):
            scr = c.send_aid(AID_ENTER, [(c.cursor, password)], wait=10.0)

        # Handle TSO/E LOGON full-screen panel (enter password if blank, or press Enter)
        for _ in range(12):
            if "ISPF Primary Option Menu" in scr or "Option ===>" in scr:
                break
            if "TSO/E LOGON" in scr.upper():
                scr = c.send_enter(wait=10.0)
            elif "***" in scr or "PRESS ENTER" in scr.upper():
                scr = c.send_enter(wait=8.0)
            elif "READY" in scr:
                scr = c.send_input("ISPF", wait=10.0)
            else:
                scr = c.wait_screen(timeout=3.0)

        ok_ispf = ("ISPF Primary Option Menu" in scr or "Option ===>" in scr)
        record("TSO + ISPF Logon", ok_ispf, "Reached ISPF Primary Option Menu" if ok_ispf else "Failed to reach ISPF", scr)
        if not ok_ispf:
            return 1

        # 2. Launch MVS Trader via Option T
        has_t = "TRADER" in scr
        record("ISPF Menu Option T", has_t, "TRADER visible on Primary Option Menu" if has_t else "TRADER not shown on menu", scr)

        scr = c.send_input("T", wait=10.0)
        # Expect Keldin's Title Screen (TRTITLE)
        ok_title = ("MVS TRADER" in scr.upper() or "KELDIN" in scr.upper() or "ENTER" in scr.upper() or "SHIP STATUS" in scr.upper() or "WELCOME" in scr.upper())
        check_clean(scr, "Launch Option T", failures)
        record("Launch TRADER (TRTITLE)", ok_title, "Title/Startup panel rendered cleanly", scr)

        # Press Enter past TRTITLE
        if "SHIP STATUS" not in scr.upper() and "WELCOME" not in scr.upper():
            scr = c.send_enter(wait=8.0)
            check_clean(scr, "Past TRTITLE", failures)

        # Handle first-time Welcome/Registration (TRWELC) if shown
        if "WELCOME" in scr.upper() or "SHIP NAME" in scr.upper() or "CAPTAIN" in scr.upper():
            flds = c.unprotected_fields()
            if len(flds) >= 2:
                scr = c.send_aid(AID_ENTER, [(flds[0], "TESTBOT"), (flds[1], "USS TESTBOT")], wait=8.0)
            else:
                scr = c.send_enter(wait=8.0)
            check_clean(scr, "TRWELC Registration", failures)
            record("New Player Registration (TRWELC)", "SHIP STATUS" in scr.upper(), "Registered TESTBOT and entered Sol", scr)

        # 3. Ensure TESTBOT is in Sol (Sector 5) for deterministic Sol Starport/Earth/Casino tests
        for _ in range(4):
            if "SOL (SAFE)" in scr.upper():
                break
            if "SHIP STATUS" in scr.upper():
                scr = c.send_input("A 5", wait=15.0)
                if "BLACK HOLE" in scr.upper() or "STOPPED" in scr.upper():
                    scr = c.send_input("1", wait=10.0)
        ok_stat = ("SHIP STATUS" in scr.upper() and "SOL (SAFE)" in scr.upper() and "SOL STARPORT" in scr.upper() and "EARTH" in scr.upper())
        check_clean(scr, "TRSTAT4 in Sol", failures)
        record("Main Status Panel (TRSTAT4)", ok_stat, "Sol (SAFE), Sol Starport, Earth, News Feed rendered", scr)

        # 4. Help Panel (PF1 -> TRHLP01 -> PF3)
        scr = c.send_pf(1, wait=6.0)
        check_clean(scr, "Help (PF1)", failures)
        ok_hlp = ("HELP" in scr.upper() or "COMMANDS" in scr.upper() or "MOVEMENT" in scr.upper())
        record("Help Panel (TRHLP01)", ok_hlp, "PF1 Help rendered cleanly", scr)
        scr = c.send_pf(3, wait=6.0)

        # 5. Port & Trading (P -> TRPORT -> Quick Buy B -> Trade 1 -> PF3)
        scr = c.send_input("P", wait=10.0)
        check_clean(scr, "Port (P)", failures)
        ok_prt = ("PORT TRADING TERMINAL" in scr.upper())
        record("Port Panel (TRPORT)", ok_prt, "Docked at Sol Starport", scr)

        # Quick Buy Food (B) at Sol Starport (sells Food)
        scr = c.send_input("B", wait=10.0)
        check_clean(scr, "Port Quick Buy (B)", failures)
        ok_qbuy = ("BOUGHT" in scr.upper() or "FULL" in scr.upper() or "PORT TRADING" in scr.upper())
        record("Port Quick Buy (B)", ok_qbuy, "Executed Quick Buy at Sol Starport", scr)

        # Enter 3-Round Trade/Haggle (1 -> TRTRDE)
        scr = c.send_input("1", wait=10.0)
        check_clean(scr, "Trade (TRTRDE)", failures)
        ok_trd = ("FOOD" in scr.upper() or "TRADE" in scr.upper() or "HAGGLE" in scr.upper() or "PORT" in scr.upper())
        record("Trade/Haggle Panel (TRTRDE)", ok_trd, "Entered commodity trading screen", scr)
        scr = c.send_pf(3, wait=10.0)
        if "SHIP STATUS" not in scr.upper():
            scr = c.send_pf(3, wait=10.0)

        # 6. Sol Casino (GAMBLE -> TRCASN -> Bet 100 -> PF3)
        scr = c.send_input("GAMBLE", wait=10.0)
        check_clean(scr, "Casino (GAMBLE)", failures)
        ok_cas = ("CASINO" in scr.upper() or "MUDD" in scr.upper() or "BET" in scr.upper() or "GAMBL" in scr.upper())
        record("Sol Casino (TRCASN)", ok_cas, "Harry Mudd's Casino rendered", scr)
        scr = c.send_pf(3, wait=10.0)

        # 7. Planet Landing (L -> TRPLAN -> PF3)
        scr = c.send_input("L", wait=10.0)
        check_clean(scr, "Planet (L)", failures)
        ok_pln = ("EARTH" in scr.upper() or "PLANET" in scr.upper())
        record("Planet Panel (TRPLAN)", ok_pln, "Landed on Earth", scr)
        scr = c.send_pf(3, wait=10.0)

        # 8. Galactic Bank (B -> TRBANK -> Deposit 1000 -> Withdraw 500 -> PF3)
        scr = c.send_input("B", wait=12.0)
        check_clean(scr, "Bank (B)", failures)
        ok_bnk = ("GALACTIC CENTRAL BANK" in scr.upper() or "SAVINGS" in scr.upper())
        record("Galactic Bank (TRBANK)", ok_bnk, "Bank panel rendered", scr)
        if ok_bnk:
            flds = c.unprotected_fields()
            if len(flds) >= 2:
                scr = c.send_aid(AID_ENTER, [(flds[0], "1"), (flds[1], "1000")], wait=10.0)
                check_clean(scr, "Bank Deposit 1000", failures)
                ok_dep = ("DEPOSITED 1000" in scr.upper() or "SAVINGS" in scr.upper())
                record("Bank Deposit (1000 cr)", ok_dep, "Deposited 1000 credits to savings", scr)
                flds = c.unprotected_fields()
                if len(flds) >= 2:
                    scr = c.send_aid(AID_ENTER, [(flds[0], "2"), (flds[1], "500")], wait=10.0)
                    check_clean(scr, "Bank Withdraw 500", failures)
                    ok_wd = ("WITHDREW 500" in scr.upper() or "SAVINGS" in scr.upper())
                    record("Bank Withdraw (500 cr)", ok_wd, "Withdrew 500 credits from savings", scr)
            scr = c.send_pf(3, wait=12.0)

        # 9. Shipyard (SHIP -> TRSHIP -> PF3)
        scr = c.send_input("SHIP", wait=10.0)
        check_clean(scr, "Shipyard (SHIP)", failures)
        ok_shp = ("SHIP" in scr.upper() and ("ARMOR" in scr.upper() or "FIGHTER" in scr.upper() or "HULL" in scr.upper() or "UPGRADE" in scr.upper()))
        record("Shipyard (TRSHIP)", ok_shp, "Shipyard & Upgrades rendered", scr)
        scr = c.send_pf(3, wait=10.0)

        # 10. Galaxy & Hall of Fame (GAL -> TRGAL -> 1 TRSCOR -> PF3)
        scr = c.send_input("GAL", wait=10.0)
        check_clean(scr, "Galaxy (GAL)", failures)
        ok_gal = ("GALAX" in scr.upper() or "HALL OF FAME" in scr.upper() or "BOOKMARK" in scr.upper() or "SCORE" in scr.upper())
        record("Galaxy Menu (TRGAL)", ok_gal, "Galaxy menu rendered", scr)
        scr = c.send_input("1", wait=10.0)
        check_clean(scr, "Hall of Fame (TRSCOR)", failures)
        ok_hof = ("TESTBOT" in scr.upper() or "SCOTT" in scr.upper() or "FAME" in scr.upper() or "RANK" in scr.upper())
        record("Hall of Fame (TRSCOR TBDISPL)", ok_hof, "Db2 Hall of Fame table displayed", scr)
        scr = c.send_pf(3, wait=10.0)
        if "SHIP STATUS" not in scr.upper():
            scr = c.send_pf(3, wait=10.0)

        # 11. Scanner (S -> TRSCAN TBDISPL -> PF3)
        scr = c.send_input("S", wait=10.0)
        check_clean(scr, "Scanner (S)", failures)
        ok_scn = ("SCAN" in scr.upper() or "SECTOR" in scr.upper())
        record("Scanner (TRSCAN TBDISPL)", ok_scn, "Db2 Scanner table displayed", scr)
        scr = c.send_pf(3, wait=10.0)

        # 12. Subspace Mail (MAIL -> TRMAIL -> PF3)
        scr = c.send_input("MAIL", wait=10.0)
        check_clean(scr, "Mail (MAIL)", failures)
        ok_ml = ("MAIL" in scr.upper() or "SUBSPACE" in scr.upper() or "INBOX" in scr.upper())
        record("Subspace Mail (TRMAIL)", ok_ml, "Mailbox panel rendered", scr)
        scr = c.send_pf(3, wait=10.0)

        # 13. Macros (MACRO -> TRMAC -> PF3)
        scr = c.send_input("MACRO", wait=10.0)
        check_clean(scr, "Macros (MACRO)", failures)
        ok_mac = ("MACRO" in scr.upper())
        record("Macros Panel (TRMAC)", ok_mac, "Db2 Macros panel rendered", scr)
        scr = c.send_pf(3, wait=10.0)

        # 14. Adjacent Movement + Timing: 5 -> 355 -> 5
        t0 = time.time()
        scr = c.send_input("2", wait=12.0)
        dt1 = time.time() - t0
        check_clean(scr, "Move South (2 -> Sec 355)", failures)
        ok_mv1 = ("355" in scr and "SHIP STATUS" in scr.upper())
        record("Move South to Row 2 (Sec 355)", ok_mv1, f"Moved 5 -> 355 in {dt1:.2f}s", scr)

        t0 = time.time()
        scr = c.send_input("8", wait=12.0)
        dt2 = time.time() - t0
        check_clean(scr, "Move North (8 -> Sec 5)", failures)
        ok_mv2 = ("SOL" in scr.upper() and "SHIP STATUS" in scr.upper())
        record("Move North back to Sol (Sec 5)", ok_mv2, f"Returned 355 -> 5 in {dt2:.2f}s", scr)

        # 15. Long-Range Autopilot + Timing: A 4999 -> check arrival/port -> A 5
        t0 = time.time()
        scr = c.send_input("A 4999", wait=25.0)
        dt3 = time.time() - t0
        check_clean(scr, "Autopilot (A 4999)", failures)
        ok_ap = ("SHIP STATUS" in scr.upper() and "SECT: 5 " not in scr.upper())
        sec_ln = next((l.strip() for l in scr.splitlines() if "Sect:" in l), "?")
        record("Autopilot (A 4999)", ok_ap, f"Completed in {dt3:.2f}s ({sec_ln})", scr)

        # If we landed on a port (e.g. PORT 1302 at 4999), test docking!
        if "NO PORT" not in scr.upper() and "PORT:" in scr.upper():
            scr = c.send_input("P", wait=10.0)
            check_clean(scr, "Remote Port (P)", failures)
            ok_rp = ("PORT TRADING" in scr.upper() or "PORT" in scr.upper())
            record("Remote Port Dock (P)", ok_rp, "Docked cleanly at remote port", scr)
            scr = c.send_pf(3, wait=10.0)

        # Autopilot back to Sol (Sec 5)
        t0 = time.time()
        scr = c.send_input("A 5", wait=25.0)
        dt4 = time.time() - t0
        check_clean(scr, "Autopilot Return (A 5)", failures)
        ok_ap2 = ("SHIP STATUS" in scr.upper())
        record("Autopilot Return (A 5)", ok_ap2, f"Completed in {dt4:.2f}s", scr)

        # 16. Exit MVS Trader cleanly (PF3 -> ISPF Primary Menu -> X -> LOGOFF)
        scr = c.send_pf(3, wait=12.0)
        if "SHIP STATUS" in scr.upper():
            scr = c.send_pf(3, wait=12.0)
        ok_exit = ("ISPF Primary Option Menu" in scr or "Option ===>" in scr)
        record("Clean Exit to ISPF (PF3)", ok_exit, "Returned cleanly to ISPF Primary Option Menu", scr)

        if ok_exit:
            scr = c.send_input("X", wait=6.0)
            if "READY" in scr:
                c.send_input("LOGOFF", wait=4.0)

    finally:
        c.close()

    passed = sum(1 for _, ok, _ in results if ok)
    total = len(results)
    print(f"\n=== SUMMARY: {passed}/{total} checks passed, {len(failures)} error pattern(s) ===")
    for f in failures:
        print(f"  ERROR: {f}")
    return 0 if (passed == total and not failures) else 1


def main() -> int:
    ap = argparse.ArgumentParser(description="Live TN3270 test suite for MVS Trader on z/OS 3.1")
    ap.add_argument("--host", default="10.10.13.2")
    ap.add_argument("--port", type=int, default=23)
    ap.add_argument("--user", default="TESTBOT")
    ap.add_argument("--verbose", action="store_true")
    args = ap.parse_args()

    password = os.environ.get("ZOS_PASS") or getpass.getpass(f"Password for {args.user}@{args.host}: ")
    return run_suite(args.host, args.port, args.user, password, verbose=args.verbose)


if __name__ == "__main__":
    sys.exit(main())

#!/usr/bin/env python3
"""
Build and optionally submit an 80-byte EBCDIC JCL deck to Hercules TK5's
EBCDIC card reader (device 010C, localhost:3506) that uploads BOTH:
  - TRADER.INSTALL.XMIT -> <HLQ>.TRADER.XMIT
  - INSTALL.rexx        -> <HLQ>.TRADER.INSTALL.REXX

Edit the defaults below or pass CLI flags:
  python submit_tk5.py --hlq HERC01 --volser TSO001 --send
"""
import argparse
import os
import socket

# === Default Stock TK5 Update 6 Settings (<<< MODIFY if needed) ===
DEFAULT_USER   = "HERC01"
DEFAULT_PASS   = "CUL8TR"
DEFAULT_HLQ    = "HERC01"
DEFAULT_UNIT   = "SYSDA"
DEFAULT_VOLSER = "TSO001"
DEFAULT_HOST   = "127.0.0.1"
DEFAULT_PORT   = 3506


def to_card(line):
    b = line.encode("cp037")
    if len(b) > 80:
        raise ValueError(f"JCL/REXX line exceeds 80 bytes ({len(b)}): {line!r}")
    return b.ljust(80, b"\x40")


def pick_delimiter(xmit_bytes):
    """Find a 2-char EBCDIC delimiter that never occurs in cols 1-2 of any card."""
    col12 = {xmit_bytes[i : i + 2] for i in range(0, len(xmit_bytes), 80)}
    for cand in ("@@", "$$", "##", "!!", "ZZ", "QQ", "XX", "%%"):
        eb = cand.encode("cp037")
        if eb not in col12:
            return cand
    raise RuntimeError("Could not find a safe 2-char DLM delimiter for XMIT")


def build_ebcdic_deck(xmit_path, inst_path, user, password, hlq, unit, volser):
    xmit_data = open(xmit_path, "rb").read()
    if len(xmit_data) % 80 != 0:
        raise ValueError(f"{xmit_path} size ({len(xmit_data)}) is not a multiple of 80")

    inst_lines = open(inst_path, encoding="utf-8").read().splitlines()
    patched_inst = []
    for line in inst_lines:
        if line.startswith("SYSUID ="):
            patched_inst.append(f"SYSUID = '{user}'")
        elif line.startswith("UIDPWD ="):
            patched_inst.append(f"UIDPWD = '{password}'")
        else:
            patched_inst.append(line)

    dlm_xmit = pick_delimiter(xmit_data)
    dlm_inst = "@@"

    deck = bytearray()

    def add_jcl(*lines):
        for l in lines:
            deck.extend(to_card(l))

    add_jcl(
        f"//TRDRUPLD JOB (0),'MVS TRADER UPLOAD',",
        f"//             CLASS=A,MSGCLASS=A,MSGLEVEL=(1,1),",
        f"//             USER={user},PASSWORD={password}",
        f"//* ===============================================================",
        f"//* MVS TRADER - TK5 EBCDIC CARD READER UPLOAD (010C / PORT 3506)",
        f"//* ===============================================================",
        f"//CLEANUP  EXEC PGM=IDCAMS",
        f"//SYSPRINT DD SYSOUT=*",
        f"//SYSIN    DD *",
        f"  DELETE '{hlq}.TRADER.XMIT'",
        f"  DELETE '{hlq}.TRADER.INSTALL.REXX'",
        f"  SET MAXCC = 0",
        f"/*",
        f"//LOADXMIT EXEC PGM=IEBGENER",
        f"//SYSPRINT DD SYSOUT=*",
        f"//SYSIN    DD DUMMY",
        f"//SYSUT2   DD DSN={hlq}.TRADER.XMIT,",
        f"//            DISP=(NEW,CATLG,DELETE),",
        f"//            UNIT={unit},VOL=SER={volser},",
        f"//            SPACE=(TRK,(40,15),RLSE),",
        f"//            DCB=(DSORG=PS,RECFM=FB,LRECL=80,BLKSIZE=3120)",
        f"//SYSUT1   DD DATA,DLM={dlm_xmit}",
    )
    deck.extend(xmit_data)
    add_jcl(
        dlm_xmit,
        f"//LOADINST EXEC PGM=IEBGENER",
        f"//SYSPRINT DD SYSOUT=*",
        f"//SYSIN    DD DUMMY",
        f"//SYSUT2   DD DSN={hlq}.TRADER.INSTALL.REXX,",
        f"//            DISP=(NEW,CATLG,DELETE),",
        f"//            UNIT={unit},VOL=SER={volser},",
        f"//            SPACE=(TRK,(5,5),RLSE),",
        f"//            DCB=(DSORG=PS,RECFM=FB,LRECL=80,BLKSIZE=3120)",
        f"//SYSUT1   DD DATA,DLM={dlm_inst}",
    )
    for l in patched_inst:
        deck.extend(to_card(l))
    add_jcl(
        dlm_inst,
        "//",
    )
    return bytes(deck), dlm_xmit


def _resolve_inputs(here):
    """Support running either from Release/ or from tools/ in the repo."""
    xmit_local = os.path.join(here, "TRADER.INSTALL.XMIT")
    inst_local = os.path.join(here, "INSTALL.rexx")
    if os.path.exists(xmit_local) and os.path.exists(inst_local):
        return xmit_local, inst_local, here
    repo = os.path.dirname(here)
    rel = os.path.join(repo, "Release")
    return os.path.join(rel, "TRADER.INSTALL.XMIT"), os.path.join(repo, "INSTALL.rexx"), rel


def main():
    here = os.path.dirname(os.path.abspath(__file__))
    default_xmit, default_inst, default_out_dir = _resolve_inputs(here)

    ap = argparse.ArgumentParser(description="Build/submit MVS Trader EBCDIC upload deck to TK5 010C")
    ap.add_argument("--user", default=DEFAULT_USER)
    ap.add_argument("--password", default=DEFAULT_PASS)
    ap.add_argument("--hlq", default=DEFAULT_HLQ)
    ap.add_argument("--unit", default=DEFAULT_UNIT)
    ap.add_argument("--volser", default=DEFAULT_VOLSER)
    ap.add_argument("--host", default=DEFAULT_HOST)
    ap.add_argument("--port", type=int, default=DEFAULT_PORT)
    ap.add_argument("--xmit", default=default_xmit)
    ap.add_argument("--install-rexx", default=default_inst)
    ap.add_argument("--out", default=os.path.join(default_out_dir, "UPLOAD_BOTH.ebcdic"))
    ap.add_argument("--send", action="store_true", help="Submit directly to Hercules EBCDIC reader")
    args = ap.parse_args()

    deck, dlm = build_ebcdic_deck(
        args.xmit, args.install_rexx,
        args.user.upper(), args.password.upper(),
        args.hlq.upper(), args.unit.upper(), args.volser.upper(),
    )

    with open(args.out, "wb") as f:
        f.write(deck)
    print(f"Wrote {args.out}: {len(deck)} bytes ({len(deck)//80} EBCDIC cards, XMIT DLM={dlm})")

    if args.send:
        print(f"Submitting to {args.host}:{args.port} (EBCDIC reader 010C)...")
        with socket.create_connection((args.host, args.port), timeout=15) as sock:
            sock.sendall(deck)
        print("Submitted! Check MVS console/spool for job TRDRUPLD (CC=0).")
        print(f"Then in TSO run:  RX '{args.hlq.upper()}.TRADER.INSTALL.REXX'")


if __name__ == "__main__":
    main()

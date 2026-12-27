#!/usr/bin/env python3
"""
Deploy MVS Trader for VM/370 CE (all 12 CMS EXECs) directly to VM/370 via
Hercules HTTP API (card reader 000C) and CMS READCARD!

Usage:
  python vm370/tools/deploy_vm370.py --http-host 127.0.0.1 --http-port 8038 --user CMSUSER
"""

import argparse
import glob
import os
import sys
import time
import urllib.parse
import urllib.request

VM_ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))


def build_readcard_deck(user: str, deck_path: str) -> int:
    """
    Build a VM/370 CP USERID + CMS :READ card deck containing all vm370/exec/*.exec.
    Each card is strictly <= 80 ASCII chars.
    """
    execs = sorted(glob.glob(os.path.join(VM_ROOT, "exec", "*.exec")))
    cards: list[str] = [f"USERID  {user.upper()}"]
    for path in execs:
        fn = os.path.splitext(os.path.basename(path))[0].upper()
        cards.append(f":READ  {fn:<8} {'EXEC':<8} A1")
        for line in open(path, encoding="utf-8").read().splitlines():
            cards.append(line[:80])
    with open(deck_path, "w", encoding="ascii", errors="replace", newline="\n") as f:
        for c in cards:
            f.write(c + "\n")
    return len(execs)


def herc_cmd(host: str, port: int, cmd: str) -> str:
    url = f"http://{host}:{port}/cgi-bin/tasks/cmd?cmd={urllib.parse.quote(cmd)}"
    return urllib.request.urlopen(url, timeout=10).read().decode("utf-8", errors="replace")


def main() -> int:
    ap = argparse.ArgumentParser(description="Deploy MVS Trader EXECs to VM/370 CE via Hercules 000C")
    ap.add_argument("--http-host", default="127.0.0.1")
    ap.add_argument("--http-port", type=int, default=8038)
    ap.add_argument("--user", default="CMSUSER", help="Target VM/370 userid (e.g. CMSUSER or TRDRSRV)")
    ap.add_argument("--deck", default=os.path.join(VM_ROOT, "tools", "mvstrader_vm370.deck"))
    args = ap.parse_args()

    cnt = build_readcard_deck(args.user, args.deck)
    deck_abs = os.path.abspath(args.deck)
    print(f"Built VM/370 card deck ({cnt} EXECs): {deck_abs}")

    # Load into Hercules virtual card reader 000C and trigger CP START 00C
    cmd = f'devinit 000c "{deck_abs}" ascii eof'
    print(f"Loading into Hercules 000C via http://{args.http_host}:{args.http_port} ...")
    herc_cmd(args.http_host, args.http_port, cmd)
    time.sleep(0.5)
    herc_cmd(args.http_host, args.http_port, "/START 00C")
    time.sleep(2.0)
    print(f"Done! Spool deck queued to {args.user.upper()}'s virtual reader.")
    print(f"In {args.user.upper()} CMS, run:\n  READCARD * * A\n  UNIINIT\n  TRADER")
    return 0


if __name__ == "__main__":
    sys.exit(main())

#!/usr/bin/env python3
"""
Deploy MVS Trader (z/OS 3.1 ISPF + Db2 13) via native z/OS FTP (port 21).
Standard library only (ftplib). Allocates PDSEs, uploads all 34 members,
and optionally submits CRDB2 / BIGBANG via SITE FILETYPE=JES.

Example:
  python zos/tools/deploy_ftp.py --host 10.10.13.2 --user SCOTT --hlq TRADER
  python zos/tools/deploy_ftp.py --host 10.10.13.2 --user SCOTT --hlq SCOTT --run-ddl --run-bigbang
"""
import argparse
import ftplib
import getpass
import glob
import io
import os
import ssl
import sys
import time

ZOS_ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def alloc_pdse(ftp, dsn, pri, sec):
    ftp.sendcmd(
        f"SITE FILETYPE=SEQ DSNTYPE=LIBRARY RECFM=FB LRECL=80 "
        f"BLKSIZE=27920 TRACKS PRIMARY={pri} SECONDARY={sec}"
    )
    try:
        ftp.mkd(f"'{dsn}'")
        print(f"  Allocated PDSE '{dsn}'")
    except ftplib.error_perm as e:
        if "521" in str(e) or "already exists" in str(e).lower():
            print(f"  PDSE '{dsn}' already exists (reusing)")
        else:
            print(f"  [WARN] MKD '{dsn}': {e}")


def upload_member(ftp, dsn, member, text):
    bio = io.BytesIO(text.encode("utf-8"))
    ftp.storlines(f"STOR '{dsn}({member})'", bio)


def submit_jcl(ftp, jcl_text, label):
    ftp.sendcmd("SITE FILETYPE=JES JESLRECL=80 JESRECFM=F")
    bio = io.BytesIO(jcl_text.encode("utf-8"))
    resp = ftp.storlines("STOR TRDRJOB", bio)
    print(f"  Submitted {label}: {resp}")
    ftp.sendcmd("SITE FILETYPE=SEQ")


def patch_hlq(text, hlq):
    if hlq == "TRADER":
        return text
    for suf in ("EXEC", "ISPPLIB", "JCLLIB", "DDL"):
        text = text.replace(f"TRADER.{suf}", f"{hlq}.{suf}")
    return text


def main():
    ap = argparse.ArgumentParser(description="Deploy MVS Trader z/OS 3.1 edition via z/OS FTP")
    ap.add_argument("--host", default="10.10.13.2", help="z/OS hostname/IP")
    ap.add_argument("--port", type=int, default=21, help="FTP port (default 21)")
    ap.add_argument("--user", default="SCOTT", help="TSO userid")
    ap.add_argument("--hlq", default="TRADER", help="Target dataset HLQ (default TRADER)")
    ap.add_argument("--cmd-dsn", default="", help="Optional CLIST/EXEC PDS to install TRADER launcher (e.g. USER.CLIST)")
    ap.add_argument("--no-tls", action="store_true", help="Disable FTPS AUTH TLS")
    ap.add_argument("--run-ddl", action="store_true", help="Submit CRDB2 via JES after upload")
    ap.add_argument("--run-bigbang", action="store_true", help="Submit BIGBANG via JES after upload")
    args = ap.parse_args()

    user = args.user.upper()
    hlq = args.hlq.upper()
    pwd = getpass.getpass(f"FTP Password for {user}@{args.host}:{args.port}: ")

    if args.no_tls:
        ftp = ftplib.FTP()
        ftp.connect(args.host, args.port, timeout=30)
        ftp.login(user, pwd)
    else:
        ctx = ssl._create_unverified_context()
        ctx.check_hostname = False
        ctx.verify_mode = ssl.CERT_NONE
        try:
            ctx.set_ciphers("DEFAULT:@SECLEVEL=0")
        except ssl.SSLError:
            pass
        ctx.minimum_version = ssl.TLSVersion.TLSv1_2
        ctx.maximum_version = ssl.TLSVersion.TLSv1_2
        ftp = ftplib.FTP_TLS(context=ctx)
        ftp.connect(args.host, args.port, timeout=30)
        ftp.auth()
        ftp.login(user, pwd)
        ftp.prot_p()
    print(f"Connected: {ftp.getwelcome()}")

    print(f"[1/3] Allocating PDSEs under '{hlq}.*' ...")
    alloc_pdse(ftp, f"{hlq}.EXEC", 30, 10)
    alloc_pdse(ftp, f"{hlq}.ISPPLIB", 20, 10)
    alloc_pdse(ftp, f"{hlq}.JCLLIB", 10, 5)
    alloc_pdse(ftp, f"{hlq}.DDL", 5, 5)

    print("[2/3] Uploading members (ASCII)...")
    ftp.sendcmd("SITE FILETYPE=SEQ TRAILINGBLANKS")
    batches = [
        (f"{hlq}.EXEC",    os.path.join(ZOS_ROOT, "exec",   "*.rexx")),
        (f"{hlq}.ISPPLIB", os.path.join(ZOS_ROOT, "panels", "*.panel")),
        (f"{hlq}.JCLLIB",  os.path.join(ZOS_ROOT, "jcl",    "*.jcl")),
        (f"{hlq}.DDL",     os.path.join(ZOS_ROOT, "ddl",    "*.sql")),
    ]
    total = 0
    for dsn, pattern in batches:
        for path in sorted(glob.glob(pattern)):
            mem = os.path.splitext(os.path.basename(path))[0].upper()
            text = patch_hlq(open(path, encoding="utf-8").read(), hlq)
            upload_member(ftp, dsn, mem, text)
            total += 1
        print(f"  Uploaded '{dsn}'")
    print(f"  Total members uploaded: {total}")

    if args.cmd_dsn:
        cmd_dsn = args.cmd_dsn.upper()
        go_txt = open(os.path.join(ZOS_ROOT, "exec", "TRDRGO.rexx"), encoding="utf-8").read()
        if hlq != "TRADER":
            go_txt = go_txt.replace("HLQ = 'TRADER'", f"HLQ = '{hlq}'")
        upload_member(ftp, cmd_dsn, "TRADER", go_txt)
        print(f"  Installed one-command launcher to '{cmd_dsn}(TRADER)'")
        au_txt = open(os.path.join(ZOS_ROOT, "exec", "TRADDUSR.rexx"), encoding="utf-8").read()
        if hlq != "TRADER":
            au_txt = au_txt.replace("TRADER.ISPPLIB", f"{hlq}.ISPPLIB")
        upload_member(ftp, cmd_dsn, "TRADDUSR", au_txt)
        print(f"  Installed RACF Add-User utility to '{cmd_dsn}(TRADDUSR)'")

    print("[3/3] Post-upload JES submissions...")
    if args.run_ddl:
        jcl = patch_hlq(open(os.path.join(ZOS_ROOT, "jcl", "CRDB2.jcl"), encoding="utf-8").read(), hlq)
        submit_jcl(ftp, jcl, "CRDB2")
        if args.run_bigbang:
            print("  Waiting 8s for CRDB2 to finish before submitting BIGBANG...")
            time.sleep(8)
    if args.run_bigbang:
        jcl = patch_hlq(open(os.path.join(ZOS_ROOT, "jcl", "BIGBANG.jcl"), encoding="utf-8").read(), hlq)
        submit_jcl(ftp, jcl, "BIGBANG")

    ftp.quit()
    print(f"\nPlay under ISPF Option 6:\n  ALTLIB ACTIVATE APPLICATION(EXEC) DATASET('{hlq}.EXEC')\n  %TRADER")
    return 0


if __name__ == "__main__":
    sys.exit(main())

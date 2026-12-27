#!/usr/bin/env python3
"""
Deploy MVS Trader (z/OS 3.1 ISPF + Db2 13) via z/OSMF REST APIs.
Standard library only (no Zowe CLI or third-party packages required).

Example:
  python zos/tools/deploy_zosmf.py --host 10.10.13.2 --port 10443 --user IBMUSER
  python zos/tools/deploy_zosmf.py --host 10.10.13.2 --user IBMUSER --run-ddl --run-bigbang
"""
import argparse
import base64
import getpass
import glob
import json
import os
import ssl
import sys
import time
import urllib.error
import urllib.request

ZOS_ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


class ZosmfClient:
    def __init__(self, host, port, user, password, insecure=True):
        self.base = f"https://{host}:{port}/zosmf"
        token = base64.b64encode(f"{user}:{password}".encode("utf-8")).decode("ascii")
        self.auth = f"Basic {token}"
        self.ctx = ssl._create_unverified_context() if insecure else ssl.create_default_context()

    def req(self, method, path, data=None, content_type="application/json"):
        url = self.base + path
        headers = {
            "Authorization": self.auth,
            "X-CSRF-ZOSMF-HEADER": "true",
        }
        if data is not None:
            if isinstance(data, str):
                data = data.encode("utf-8")
            headers["Content-Type"] = content_type
        r = urllib.request.Request(url, data=data, headers=headers, method=method)
        try:
            with urllib.request.urlopen(r, context=self.ctx, timeout=60) as resp:
                return resp.status, resp.read().decode("utf-8", errors="replace")
        except urllib.error.HTTPError as e:
            return e.code, e.read().decode("utf-8", errors="replace")

    def alloc_pdse(self, dsn, primary=20, secondary=10):
        body = json.dumps({
            "dsorg": "PO",
            "alcunit": "TRK",
            "primary": primary,
            "secondary": secondary,
            "dirblk": 20,
            "recfm": "FB",
            "lrecl": 80,
            "blksize": 27920,
            "dsntype": "LIBRARY",
        })
        code, txt = self.req("POST", f"/restfiles/ds/{dsn}", body)
        if code in (200, 201):
            print(f"  Allocated PDSE {dsn}")
        elif code == 500 and ("already exists" in txt.lower() or "duplicate" in txt.lower()):
            print(f"  PDSE {dsn} already exists (reusing)")
        else:
            print(f"  [WARN] Alloc {dsn} HTTP {code}: {txt[:200]}")

    def put_member(self, dsn, member, text):
        code, txt = self.req(
            "PUT",
            f"/restfiles/ds/{dsn}({member})",
            text,
            content_type="text/plain; charset=UTF-8",
        )
        if code not in (200, 201, 204):
            raise RuntimeError(f"PUT {dsn}({member}) failed HTTP {code}: {txt[:300]}")

    def submit_dsn(self, dsn_member):
        body = json.dumps({"file": f"//'{dsn_member}'"})
        code, txt = self.req("PUT", "/restjobs/jobs", body)
        if code not in (200, 201):
            raise RuntimeError(f"SUBMIT {dsn_member} failed HTTP {code}: {txt[:300]}")
        info = json.loads(txt)
        jobname, jobid = info["jobname"], info["jobid"]
        print(f"  Submitted {jobname} ({jobid})...")
        for _ in range(180):
            time.sleep(2)
            c2, t2 = self.req("GET", f"/restjobs/jobs/{jobname}/{jobid}")
            if c2 == 200:
                st = json.loads(t2)
                if st.get("status") == "OUTPUT":
                    print(f"  {jobname} ({jobid}) finished: {st.get('retcode')}")
                    return st.get("retcode")
        print(f"  [WARN] Timed out waiting for {jobname} ({jobid})")
        return None


def main():
    ap = argparse.ArgumentParser(description="Deploy MVS Trader z/OS 3.1 edition via z/OSMF")
    ap.add_argument("--host", default="10.10.13.2", help="z/OSMF hostname/IP")
    ap.add_argument("--port", type=int, default=10443, help="z/OSMF HTTPS port (default 10443)")
    ap.add_argument("--user", default="IBMUSER", help="TSO userid")
    ap.add_argument("--hlq", default="TRADER", help="Target dataset HLQ (default TRADER)")
    ap.add_argument("--run-ddl", action="store_true", help="Submit CRDB2 after upload")
    ap.add_argument("--run-bigbang", action="store_true", help="Submit BIGBANG after upload")
    args = ap.parse_args()

    user = args.user.upper()
    hlq = args.hlq.upper()
    pwd = getpass.getpass(f"Password for {user}@{args.host}:{args.port}: ")

    cli = ZosmfClient(args.host, args.port, user, pwd)

    print(f"[1/3] Allocating PDSEs under {hlq}.* ...")
    cli.alloc_pdse(f"{hlq}.EXEC", 30, 10)
    cli.alloc_pdse(f"{hlq}.ISPPLIB", 20, 10)
    cli.alloc_pdse(f"{hlq}.JCLLIB", 10, 5)
    cli.alloc_pdse(f"{hlq}.DDL", 5, 5)

    print("[2/3] Uploading members...")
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
            text = open(path, encoding="utf-8").read()
            if hlq != "TRADER":
                text = text.replace("TRADER.EXEC", f"{hlq}.EXEC")
                text = text.replace("TRADER.ISPPLIB", f"{hlq}.ISPPLIB")
                text = text.replace("TRADER.JCLLIB", f"{hlq}.JCLLIB")
                text = text.replace("TRADER.DDL", f"{hlq}.DDL")
            cli.put_member(dsn, mem, text)
            total += 1
        print(f"  Uploaded {dsn}")
    print(f"  Total members uploaded: {total}")

    print("[3/3] Post-upload jobs...")
    if args.run_ddl:
        cli.submit_dsn(f"{hlq}.JCLLIB(CRDB2)")
    if args.run_bigbang:
        cli.submit_dsn(f"{hlq}.JCLLIB(BIGBANG)")
    if not args.run_ddl and not args.run_bigbang:
        print(f"  Done! Submit {hlq}.JCLLIB(CRDB2) then {hlq}.JCLLIB(BIGBANG), or re-run with --run-ddl --run-bigbang.")
    print(f"\nPlay under ISPF Option 6:\n  ALTLIB ACTIVATE APPLICATION(EXEC) DATASET('{hlq}.EXEC')\n  %TRADER")


if __name__ == "__main__":
    sys.exit(main())

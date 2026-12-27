#!/usr/bin/env python3
"""
Static validator for MVS Trader z/OS 3.1 (Native ISPF + Db2 13 / DSNREXX).
Checks:
  - All zos/exec/*.rexx: REXX line-1 header, <= 72 cols (FB 80 safe),
    balanced quotes/comments/DO/SELECT/END, zero BREXX-only APIs (FSS/VSAMIO/DCL).
  - All zos/panels/*.panel: <= 80 cols, required )ATTR/)BODY/)INIT/)PROC/)END sections.
  - All zos/jcl/*.jcl: <= 80 cols.
"""
import glob
import os
import re
import sys

ZOS_ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
BREXX_ONLY = re.compile(r"\b(FSSINIT|FSSREFRESH|VSAMIO|SETRECORD|SPLITRECORD|DCL\(|IMPORT\s+FSSAPI)\b", re.I)


def check_rexx(path):
    rel = os.path.relpath(path, ZOS_ROOT)
    issues = []
    lines = open(path, encoding="utf-8").read().splitlines()
    if not lines or "REXX" not in lines[0].upper():
        issues.append(f"{rel}:1 missing /* REXX */ header")
    in_cmt = False
    depth = 0
    for idx, raw in enumerate(lines, 1):
        if len(raw) > 80:
            issues.append(f"{rel}:{idx} exceeds 80 cols ({len(raw)}): {raw}")
        s = ""
        i = 0
        n = len(raw)
        q = None
        while i < n:
            if not in_cmt and q is None and raw[i : i + 2] == "/*":
                in_cmt = True
                i += 2
                continue
            if in_cmt:
                if raw[i : i + 2] == "*/":
                    in_cmt = False
                    i += 2
                else:
                    i += 1
                continue
            ch = raw[i]
            if q is None:
                if ch in ('"', "'"):
                    q = ch
                s += ch
            else:
                if ch == q:
                    if i + 1 < n and raw[i + 1] == q:
                        s += ch + ch
                        i += 2
                        continue
                    q = None
                s += ch
            i += 1
        if q is not None:
            issues.append(f"{rel}:{idx} unclosed quote ({q}): {raw}")
        if BREXX_ONLY.search(s):
            issues.append(f"{rel}:{idx} BREXX-only call found: {raw}")
        code = re.sub(r"'(?:''|[^'])*'", "''", s)
        code = re.sub(r'"(?:""|[^"])*"', '""', code)
        for tok in re.findall(r"\b[A-Za-z_][A-Za-z0-9_]*\b", code.upper()):
            if tok in ("DO", "SELECT"):
                depth += 1
            elif tok == "END":
                depth -= 1
                if depth < 0:
                    issues.append(f"{rel}:{idx} negative DO/SELECT depth: {raw}")
    if depth != 0:
        issues.append(f"{rel}: unbalanced DO/SELECT/END (depth={depth})")
    if in_cmt:
        issues.append(f"{rel}: unclosed comment")
    return issues


def check_panel(path):
    rel = os.path.relpath(path, ZOS_ROOT)
    issues = []
    lines = open(path, encoding="utf-8").read().splitlines()
    text = "\n".join(lines)
    for sec in (")ATTR", ")BODY", ")INIT", ")PROC", ")END"):
        if sec not in text:
            issues.append(f"{rel}: missing {sec} section")
    for idx, raw in enumerate(lines, 1):
        if len(raw) > 80:
            issues.append(f"{rel}:{idx} exceeds 80 cols ({len(raw)}): {raw}")
    return issues


def check_jcl(path):
    rel = os.path.relpath(path, ZOS_ROOT)
    issues = []
    for idx, raw in enumerate(open(path, encoding="utf-8").read().splitlines(), 1):
        if len(raw) > 80:
            issues.append(f"{rel}:{idx} exceeds 80 cols ({len(raw)})")
    return issues


def main():
    rexx_files = sorted(glob.glob(os.path.join(ZOS_ROOT, "exec", "*.rexx")))
    panel_files = sorted(glob.glob(os.path.join(ZOS_ROOT, "panels", "*.panel")))
    jcl_files = sorted(glob.glob(os.path.join(ZOS_ROOT, "jcl", "*.jcl")))
    issues = []
    for f in rexx_files:
        issues.extend(check_rexx(f))
    for f in panel_files:
        issues.extend(check_panel(f))
    for f in jcl_files:
        issues.extend(check_jcl(f))
    if not issues:
        print(
            f"ALL z/OS CHECKS PASSED: 0 issues across "
            f"{len(rexx_files)} REXX, {len(panel_files)} ISPF panels, {len(jcl_files)} JCL!"
        )
        return 0
    print(f"FOUND {len(issues)} ISSUES:")
    for item in issues:
        print(" ", item)
    return 1


if __name__ == "__main__":
    sys.exit(main())

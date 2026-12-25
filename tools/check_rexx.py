#!/usr/bin/env python3
"""
Static sanity checker for MVS Trader BREXX/370 source files.
Checks:
  - REXX header comment on line 1
  - Balanced quotes and comments
  - Balanced DO / SELECT / END blocks
  - INSTALL.rexx line length <= 72 columns (card-reader / FB 80 safe)
  - No CP037/CP1047-ambiguous square brackets [ ] inside FSSTEXT/FSSFIELD literals
"""
import glob
import os
import re
import sys

REPO_ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def check_all(repo_root=REPO_ROOT):
    files = [
        os.path.join(repo_root, "INSTALL.rexx"),
        os.path.join(repo_root, "cmdproc", "TRADER.clist"),
    ] + sorted(glob.glob(os.path.join(repo_root, "source", "*.rexx")))

    issues = []
    for path in files:
        if not os.path.exists(path):
            issues.append(f"Missing expected file: {path}")
            continue
        rel = os.path.relpath(path, repo_root)
        lines = open(path, encoding="utf-8").read().splitlines()
        if not lines or "REXX" not in lines[0].upper():
            issues.append(f"{rel}:1 missing REXX comment on line 1")

        in_cmt = False
        depth = 0
        for idx, raw in enumerate(lines, 1):
            if os.path.basename(path) == "INSTALL.rexx" and len(raw) > 72:
                issues.append(f"{rel}:{idx} exceeds 72 cols ({len(raw)}): {raw}")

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

            if re.search(r"\bFSS(?:TEXT|FIELD)\b", s, re.I):
                for lit in re.findall(r"'(?:''|[^'])*'|\"(?:\"\"|[^\"])*\"", s):
                    if "[" in lit or "]" in lit:
                        issues.append(f"{rel}:{idx} square bracket in FSS literal: {lit}")

            code = re.sub(r"'(?:''|[^'])*'", "''", s)
            code = re.sub(r'"(?:""|[^"])*"', '""', code)
            tokens = re.findall(r"\b[A-Za-z_][A-Za-z0-9_]*\b", code.upper())
            for tok in tokens:
                if tok in ("DO", "SELECT"):
                    depth += 1
                elif tok == "END":
                    depth -= 1
                    if depth < 0:
                        issues.append(f"{rel}:{idx} negative DO/SELECT depth: {raw}")

        if depth != 0:
            issues.append(f"{rel}: unbalanced DO/SELECT/END (final depth={depth})")
        if in_cmt:
            issues.append(f"{rel}: unclosed block comment")

    return len(files), issues


def main():
    count, issues = check_all()
    if not issues:
        print(f"ALL CHECKS PASSED: 0 issues across {count} REXX files.")
        return 0
    print(f"FOUND {len(issues)} ISSUES:")
    for item in issues:
        print(" ", item)
    return 1


if __name__ == "__main__":
    sys.exit(main())

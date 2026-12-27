#!/usr/bin/env python3
"""Static validator for MVS Trader VM/370 CE (CMS BREXX/370) EXECs."""
import glob, os, re, sys

VM_ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))


def check_exec(path):
    rel = os.path.relpath(path, VM_ROOT)
    issues = []
    lines = open(path, encoding="utf-8").read().splitlines()
    if not lines or "REXX" not in lines[0].upper():
        issues.append(f"{rel}:1 missing /* REXX */ header")
    depth = 0
    in_cmt = False
    for idx, raw in enumerate(lines, 1):
        if len(raw) > 80:
            issues.append(f"{rel}:{idx} exceeds 80 cols ({len(raw)}): {raw}")
        s = raw
        if in_cmt:
            if "*/" in s:
                s = s.split("*/", 1)[1]
                in_cmt = False
            else:
                continue
        while "/*" in s:
            pre, rest = s.split("/*", 1)
            if "*/" in rest:
                s = pre + " " + rest.split("*/", 1)[1]
            else:
                s = pre
                in_cmt = True
                break
        q = None
        i = 0
        while i < len(s):
            ch = s[i]
            if q is None:
                if ch in ("'", '"'):
                    q = ch
            else:
                if ch == q:
                    if i + 1 < len(s) and s[i + 1] == q:
                        i += 1
                    else:
                        q = None
            i += 1
        if q is not None:
            issues.append(f"{rel}:{idx} unclosed quote ({q}): {raw}")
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


def main():
    files = sorted(glob.glob(os.path.join(VM_ROOT, "exec", "*.exec")))
    all_issues = []
    for p in files:
        all_issues.extend(check_exec(p))
    if all_issues:
        print(f"FOUND {len(all_issues)} ISSUES:")
        for it in all_issues:
            print(" ", it)
        return 1
    print(f"ALL VM/370 CHECKS PASSED: 0 issues across {len(files)} CMS EXECs!")
    return 0


if __name__ == "__main__":
    sys.exit(main())

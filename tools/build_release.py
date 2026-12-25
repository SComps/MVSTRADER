#!/usr/bin/env python3
"""
Reproducible release builder for MVS Trader (BREXX/370 3.1.2 / MVS 3.8J TK5).

Runs static REXX validation and generates Release/:
  - TRADER.INSTALL.XMIT   (nested CP037 IBM NETDATA XMIT of SOURCE, JCLLIB, CMDPROC)
  - INSTALL.rexx          (interactive 3270 FSS installer)
  - GAMES.panel           (optional ISPF Games menu panel)
  - UPLOAD.jcl            (ASCII JCL for 000C to pre-allocate datasets + load INSTALL.rexx)
  - UPLOAD_BOTH.ebcdic    (EBCDIC card deck for TK5 010C / port 3506)
  - submit_tk5.py         (helper to customize/submit UPLOAD_BOTH.ebcdic)
  - README.txt            (release quick-start & installation guide)
  - MVSTRADER-Release.zip (all of the above packaged for GitHub Releases)
"""
import datetime
import hashlib
import os
import shutil
import struct
import sys
import zipfile

TOOLS_DIR = os.path.dirname(os.path.abspath(__file__))
REPO_ROOT = os.path.dirname(TOOLS_DIR)
sys.path.insert(0, TOOLS_DIR)

import check_rexx
import submit_tk5


def _tu(key, *values):
    out = bytearray(struct.pack(">HH", key, len(values)))
    for v in values:
        out.extend(struct.pack(">H", len(v)))
        out.extend(v)
    return bytes(out)


def _enc(s):
    return s.encode("cp037")


def _segment_record(payload, is_control=False):
    out = bytearray()
    n = len(payload)
    pos = 0
    first = True
    while True:
        chunk = payload[pos : pos + 253]
        pos += len(chunk)
        last = pos >= n
        flags = 0
        if first:
            flags |= 0x80
        if last:
            flags |= 0x40
        if is_control:
            flags |= 0x20
        out.append(len(chunk) + 2)
        out.append(flags)
        out.extend(chunk)
        first = False
        if last:
            break
    return bytes(out)


def build_iebcopy_pds(members_raw_blocks, lrecl, blksize, recfm):
    container_blksize = blksize + 20
    copyr1 = bytearray()
    copyr1.append(0x00)
    copyr1.extend(b"\xca\x6d\x0f")
    copyr1.extend(struct.pack(">HHH", 0x0200, blksize, lrecl))
    copyr1.append(recfm)
    copyr1.extend(b"\x00\x00\x00")
    copyr1.extend(struct.pack(">H", container_blksize))
    copyr1.extend(bytes.fromhex("3030200f00007ff80459000fe5a200002210"))
    copyr1.extend(b"\x00" * (52 - len(copyr1)))

    copyr2 = bytearray(276)
    copyr2[0] = 1
    struct.pack_into(">HHHHH", copyr2, 22, 0, 0, 99, 14, 1500)

    trks_per_cyl = 15
    tt = 1
    r = 1
    max_r_per_trk = 8

    def next_ttr():
        nonlocal tt, r
        cur = (tt, r)
        r += 1
        if r > max_r_per_trk:
            tt += 1
            r = 1
        return cur

    def make_data_rec(ttr, blk):
        t_val, r_val = ttr
        cc = t_val // trks_per_cyl
        hh = t_val % trks_per_cyl
        hdr = struct.pack(">BBHHHBBH", 0, 0, 0, cc, hh, r_val, 0, len(blk))
        return hdr + blk

    member_ttrs = {}
    data_records = []
    for name in sorted(members_raw_blocks.keys()):
        blocks = members_raw_blocks[name]
        first_ttr = None
        for blk in blocks:
            ttr = next_ttr()
            if first_ttr is None:
                first_ttr = ttr
            data_records.append(make_data_rec(ttr, blk))
        if first_ttr is None:
            first_ttr = next_ttr()
        data_records.append(make_data_rec(next_ttr(), b""))
        member_ttrs[name] = first_ttr

    dir_entries = []
    for name in sorted(member_ttrs.keys()):
        m_tt, m_r = member_ttrs[name]
        ebcdic_name = _enc(name.upper().ljust(8)[:8])
        dir_entries.append(ebcdic_name + struct.pack(">HBB", m_tt, m_r, 0))
    dir_entries.append(b"\xff" * 8 + b"\x00\x00\x00\x00")

    dir_blocks = []
    cur_blk = bytearray(2)
    last_key = b"\xff" * 8
    for entry in dir_entries:
        if len(cur_blk) + len(entry) > 256:
            struct.pack_into(">H", cur_blk, 0, len(cur_blk))
            cur_blk.extend(b"\x00" * (256 - len(cur_blk)))
            dir_blocks.append((last_key, bytes(cur_blk)))
            cur_blk = bytearray(2)
        cur_blk.extend(entry)
        last_key = entry[:8]
    struct.pack_into(">H", cur_blk, 0, len(cur_blk))
    cur_blk.extend(b"\x00" * (256 - len(cur_blk)))
    dir_blocks.append((b"\xff" * 8, bytes(cur_blk)))

    dir_records = []
    for hkey, blk in dir_blocks:
        hdr = struct.pack(">BBHHHBBH", 0, 0, 0, 0, 0, 0, 8, 256)
        dir_records.append(hdr + hkey + blk + (b"\x00" * 12))

    return [bytes(copyr1), bytes(copyr2)] + dir_records + data_records


def pack_pds_xmit(dsn_parts, members_raw_blocks, lrecl, blksize, recfm, dirblks=25):
    ieb_records = build_iebcopy_pds(members_raw_blocks, lrecl, blksize, recfm)
    total_size = sum(len(r) for r in ieb_records)
    now = datetime.datetime.now().strftime("%Y%m%d%H%M%S")

    inmr01 = (
        _enc("INMR01")
        + _tu(0x0042, b"\x50")
        + _tu(0x1011, _enc("ORIGNODE"))
        + _tu(0x1012, _enc("ORIGUID"))
        + _tu(0x1001, _enc("DESTNODE"))
        + _tu(0x1002, _enc("DESTUID"))
        + _tu(0x1024, _enc(now))
        + _tu(0x102F, b"\x01")
    )
    inmr02_ieb = (
        _enc("INMR02")
        + struct.pack(">I", 1)
        + _tu(0x1028, _enc("IEBCOPY"))
        + _tu(0x102C, struct.pack(">I", total_size))
        + _tu(0x003C, struct.pack(">H", 0x0200))
        + _tu(0x8012, b"\x00")
        + _tu(0x0042, struct.pack(">I", lrecl))
        + _tu(0x0030, struct.pack(">I", blksize))
        + _tu(0x0049, struct.pack(">H", recfm << 8))
        + _tu(0x000C, struct.pack(">I", dirblks)[1:])
        + _tu(0x0002, *[_enc(p) for p in dsn_parts])
    )
    inmr02_inm = (
        _enc("INMR02")
        + struct.pack(">I", 1)
        + _tu(0x1028, _enc("INMCOPY"))
        + _tu(0x102C, struct.pack(">I", total_size))
        + _tu(0x003C, struct.pack(">H", 0x4000))
        + _tu(0x0042, struct.pack(">I", blksize + 16))
        + _tu(0x0030, struct.pack(">I", blksize + 20))
        + _tu(0x0049, struct.pack(">H", 0x4802))
    )
    inmr03 = (
        _enc("INMR03")
        + _tu(0x102C, struct.pack(">I", total_size))
        + _tu(0x003C, struct.pack(">H", 0x4000))
        + _tu(0x0042, struct.pack(">H", 80))
        + _tu(0x0049, struct.pack(">H", 0x0001))
    )
    inmr06 = _enc("INMR06")

    stream = bytearray()
    for ctl in (inmr01, inmr02_ieb, inmr02_inm, inmr03):
        stream.extend(_segment_record(ctl, is_control=True))
    for rec in ieb_records:
        stream.extend(_segment_record(rec, is_control=False))
    stream.extend(_segment_record(inmr06, is_control=True))

    rem = len(stream) % 80
    if rem:
        stream.extend(b"\x00" * (80 - rem))
    return bytes(stream)


def text_to_fb_blocks(text, lrecl=80, blksize=8000):
    raw = bytearray()
    for line in text.splitlines():
        b = line.encode("cp037", errors="replace")[:lrecl].ljust(lrecl, b"\x40")
        raw.extend(b)
    return [bytes(raw[i : i + blksize]) for i in range(0, len(raw), blksize)]


def text_to_vb_blocks(text, lrecl=256, blksize=1024):
    max_data = lrecl - 4
    blocks = []
    cur = bytearray()
    for line in text.splitlines():
        b = line.encode("cp037", errors="replace")[:max_data]
        if len(b) == 0:
            b = b"\x40"
        rdw = struct.pack(">HH", len(b) + 4, 0) + b
        if len(cur) + len(rdw) + 4 > blksize:
            bdw = struct.pack(">HH", len(cur) + 4, 0)
            blocks.append(bytes(bdw + cur))
            cur = bytearray()
        cur.extend(rdw)
    if cur:
        bdw = struct.pack(">HH", len(cur) + 4, 0)
        blocks.append(bytes(bdw + cur))
    return blocks


def binary_to_fb_blocks(raw, blksize=3200):
    assert len(raw) % 80 == 0
    return [raw[i : i + blksize] for i in range(0, len(raw), blksize)]


def build_upload_jcl(inst_path):
    inst_text = open(inst_path, encoding="utf-8").read().rstrip("\n")
    return (
        "//TRDRPREP JOB (0),'MVS TRADER PREP',CLASS=A,MSGCLASS=A,\n"
        "//             MSGLEVEL=(1,1),USER=HERC01,PASSWORD=CUL8TR\n"
        "//* ===============================================================\n"
        "//* MVS TRADER - PRE-ALLOCATE DATASETS & LOAD INSTALL.REXX (000C)\n"
        "//* Edit USER/PASSWORD, HERC01 HLQ, and VOL=SER=TSO001 as needed.\n"
        "//* ===============================================================\n"
        "//CLEANUP  EXEC PGM=IDCAMS\n"
        "//SYSPRINT DD SYSOUT=*\n"
        "//SYSIN    DD *\n"
        "  DELETE 'HERC01.TRADER.XMIT'\n"
        "  DELETE 'HERC01.TRADER.INSTALL.REXX'\n"
        "  SET MAXCC = 0\n"
        "/*\n"
        "//ALLOCXM  EXEC PGM=IEFBR14\n"
        "//XMITDS   DD DSN=HERC01.TRADER.XMIT,\n"
        "//            DISP=(NEW,CATLG,DELETE),\n"
        "//            UNIT=SYSDA,VOL=SER=TSO001,\n"
        "//            SPACE=(TRK,(40,15)),\n"
        "//            DCB=(DSORG=PS,RECFM=FB,LRECL=80,BLKSIZE=3120)\n"
        "//LOADINST EXEC PGM=IEBGENER\n"
        "//SYSPRINT DD SYSOUT=*\n"
        "//SYSIN    DD DUMMY\n"
        "//SYSUT2   DD DSN=HERC01.TRADER.INSTALL.REXX,\n"
        "//            DISP=(NEW,CATLG,DELETE),\n"
        "//            UNIT=SYSDA,VOL=SER=TSO001,\n"
        "//            SPACE=(TRK,(5,5),RLSE),\n"
        "//            DCB=(DSORG=PS,RECFM=FB,LRECL=80,BLKSIZE=3120)\n"
        "//SYSUT1   DD DATA,DLM=@@\n"
        + inst_text
        + "\n@@\n//\n"
    )


def main():
    count, issues = check_rexx.check_all(REPO_ROOT)
    if issues:
        print(f"ABORTING: {len(issues)} REXX check issue(s) found:")
        for item in issues:
            print(" ", item)
        return 1
    print(f"[1/4] Static check passed ({count} REXX files, 0 issues).")

    rel_dir = os.path.join(REPO_ROOT, "Release")
    os.makedirs(rel_dir, exist_ok=True)

    # Pack SOURCE, JCLLIB, CMDPROC into nested TRADER.INSTALL.XMIT
    src_members = {}
    for fn in sorted(os.listdir(os.path.join(REPO_ROOT, "source"))):
        if fn.lower().endswith(".rexx"):
            mname = os.path.splitext(fn)[0].upper()
            txt = open(os.path.join(REPO_ROOT, "source", fn), encoding="utf-8").read()
            src_members[mname] = text_to_vb_blocks(txt, lrecl=256, blksize=1024)
    xmit_source = pack_pds_xmit(["TRADER", "SOURCE"], src_members, 256, 1024, 0x50, 25)

    jcl_members = {}
    for fn in sorted(os.listdir(os.path.join(REPO_ROOT, "jcllib"))):
        if fn.lower().endswith(".jcl"):
            mname = os.path.splitext(fn)[0].upper()
            txt = open(os.path.join(REPO_ROOT, "jcllib", fn), encoding="utf-8").read()
            jcl_members[mname] = text_to_fb_blocks(txt, lrecl=80, blksize=8000)
    xmit_jcllib = pack_pds_xmit(["TRADER", "JCLLIB"], jcl_members, 80, 8000, 0x90, 25)

    cmd_members = {}
    for fn in sorted(os.listdir(os.path.join(REPO_ROOT, "cmdproc"))):
        if fn.lower().endswith(".clist"):
            mname = os.path.splitext(fn)[0].upper()
            txt = open(os.path.join(REPO_ROOT, "cmdproc", fn), encoding="utf-8").read()
            cmd_members[mname] = text_to_fb_blocks(txt, lrecl=80, blksize=8000)
    xmit_cmdproc = pack_pds_xmit(["TRADER", "CMDPROC"], cmd_members, 80, 8000, 0x90, 25)

    top_members = {
        "SOURCE": binary_to_fb_blocks(xmit_source, 3200),
        "JCLLIB": binary_to_fb_blocks(xmit_jcllib, 3200),
        "CMDPROC": binary_to_fb_blocks(xmit_cmdproc, 3200),
    }
    xmit_top = pack_pds_xmit(["TRADER", "INSTALL"], top_members, 80, 3200, 0x90, 5)

    out_xmit = os.path.join(rel_dir, "TRADER.INSTALL.XMIT")
    with open(out_xmit, "wb") as f:
        f.write(xmit_top)
    print(f"[2/4] Built TRADER.INSTALL.XMIT ({len(xmit_top)} bytes, {len(xmit_top)//80} cards).")

    # Stage companion files
    inst_src = os.path.join(REPO_ROOT, "INSTALL.rexx")
    shutil.copy2(inst_src, os.path.join(rel_dir, "INSTALL.rexx"))
    shutil.copy2(os.path.join(REPO_ROOT, "ispplib", "GAMES.panel"), os.path.join(rel_dir, "GAMES.panel"))
    shutil.copy2(os.path.join(TOOLS_DIR, "submit_tk5.py"), os.path.join(rel_dir, "submit_tk5.py"))

    with open(os.path.join(rel_dir, "UPLOAD.jcl"), "w", encoding="utf-8", newline="\n") as f:
        f.write(build_upload_jcl(inst_src))

    deck, dlm = submit_tk5.build_ebcdic_deck(
        out_xmit, inst_src,
        submit_tk5.DEFAULT_USER, submit_tk5.DEFAULT_PASS,
        submit_tk5.DEFAULT_HLQ, submit_tk5.DEFAULT_UNIT, submit_tk5.DEFAULT_VOLSER,
    )
    out_ebcdic = os.path.join(rel_dir, "UPLOAD_BOTH.ebcdic")
    with open(out_ebcdic, "wb") as f:
        f.write(deck)
    print(f"[3/4] Built UPLOAD_BOTH.ebcdic ({len(deck)} bytes, {len(deck)//80} cards, DLM={dlm}).")

    # Copy release README from docs/INSTALL.md if Release/README.txt doesn't exist
    readme_txt = os.path.join(rel_dir, "README.txt")
    install_md = os.path.join(REPO_ROOT, "docs", "INSTALL.md")
    if os.path.exists(install_md):
        shutil.copy2(install_md, readme_txt)

    # Package MVSTRADER-Release.zip
    zip_path = os.path.join(rel_dir, "MVSTRADER-Release.zip")
    members = [
        "README.txt",
        "TRADER.INSTALL.XMIT",
        "INSTALL.rexx",
        "UPLOAD_BOTH.ebcdic",
        "submit_tk5.py",
        "UPLOAD.jcl",
        "GAMES.panel",
    ]
    with zipfile.ZipFile(zip_path, "w", zipfile.ZIP_DEFLATED) as zf:
        for name in members:
            p = os.path.join(rel_dir, name)
            if os.path.exists(p):
                zf.write(p, arcname=name)

    sha = hashlib.sha256(open(zip_path, "rb").read()).hexdigest()
    print(f"[4/4] Packaged {zip_path} ({os.path.getsize(zip_path)} bytes)")
    print(f"      SHA-256: {sha}")
    return 0


if __name__ == "__main__":
    sys.exit(main())

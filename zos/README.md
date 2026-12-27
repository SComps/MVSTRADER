# MVS Trader for z/OS 3.1 (Native ISPF + Db2 13)

A 100% native **z/OS 3.1** port of MVS Trader using **IBM TSO/E REXX**, **ISPF Dialog Manager** (including `AREA(DYNAMIC)` and `TBDISPL`), and **Db2 13 (`DSNREXX`)** — zero BREXX/370 or system-library modifications required.

Tested live on **z/OS 3.1 ADCD (`VS01`)** with Db2 13 (`DBD1`) and multiple simultaneous players across Mod-2 (24×80) and Mod-4 (43×80) 3270 terminals.

## Highlights vs. MVS 3.8J Edition
- **Db2 13 (`DBD1`) Relational Backend:** 11 indexed tables in Db2 13 implicit UTS (`TRDRDB`) with `GRANT ALL ... TO PUBLIC` and native concurrent multi-user locking.
- **Native `DSNREXX` Setup (`CRDB2`):** Creates the database, tables, indexes, and grants using only `DB2V13.SDSNLOAD` — no `DSNTEP2` or `RUNLIB.LOAD` required.
- **Full 122,500-Sector Galaxy (`BIGBANG`):** Populates all 122,500 sectors, Sol / Earth / Solar System Safe Zone, ~30,000 ports, ~6,000 planets, 6 NPCs, and the Cabal Stronghold (`85085`) directly into Db2.
- **Instant SQL Queries:** 3×3 mini-map (`LEFT JOIN`), `TBDISPL` Scanner, Hall of Fame (`ORDER BY`), My Planets, and `TRDRTICK` world simulation ticks execute as indexed SQL queries.
- **Zero-Touch ISPF `LIBDEF`:** Dynamically attaches `TRADER.ISPPLIB` on entry and releases it on exit (`TRTITLE` renders Keldin's 24×80 title card in full color via `AREA(DYNAMIC)`).
- **Full v2.0 Gameplay:** Supply/Demand port pricing + 3-round haggling, Harry Mudd's Sol Casino, Planet Productivity + Take All + Destroy, Galactic Bank (savings/loans/bounty hunter), Ship Armor + 25% Salvage + Rogue Mercenaries + Cabal Stronghold, Offline Subspace Mailbox, Remote Port Intel, Command Stacking (`;`), Replay, and Db2-backed Macros.

---

## Repository Layout (`zos/`)
- `zos/ddl/TRADER.sql` — Db2 13 DDL (database `TRDRDB`, 11 tables, indexes, `GRANT ... TO PUBLIC`)
- `zos/exec/*.rexx` — 11 native IBM TSO/E REXX modules (`TRADER`, `TRPORT`, `TRPLANET`, `TRBANK`, `TRSHIP`, `TRGALAXY`, `TRCOMBAT`, `UNIINIT`, `TRDRTICK`, `CRDB2`, `TRDRGO`)
- `zos/panels/*.panel` — 20 native ISPF panels (`TRTITLE`, `TRWELC`, `TRSTAT`, `TRSTAT4`, `TRHLP01`, `TRPORT`, `TRTRDE`, `TRCASN`, `TRPLAN`, `TRPINV`, `TRBANK`, `TRSHIP`, `TRGAL`, `TRMAIL`, `TRBTL`, `TRAUTO`, `TRMAC`, `TRSCAN`, `TRSCOR`, `TRMYPL`)
- `zos/jcl/` — Batch JCL (`ALLOC.jcl`, `CRDB2.jcl`, `BIGBANG.jcl`, `TRDRTICK.jcl`) and Started Task PROC (`TRDRTICK.proc`)
- `zos/tools/` — Explicit FTPS deployer (`deploy_ftp.py`), z/OSMF deployer (`deploy_zosmf.py`), and static REXX/ISPF/JCL checker (`check_zos.py`)

---

## Installation on z/OS 3.1 ADCD (`DBD1`)

### Option A: One-Command Explicit FTPS Deploy (Recommended)
Requires only Python 3 standard library (`FTPD1` Explicit FTPS / TLS 1.2):
```sh
python zos/tools/deploy_ftp.py --host 10.10.13.2 --user SCOTT \
  --cmd-dsn SYS1.VS01.TSO.CLIST --run-ddl --run-bigbang
```
What this does automatically (prompting securely for your password):
1. Allocates `TRADER.EXEC`, `TRADER.ISPPLIB`, `TRADER.JCLLIB`, and `TRADER.DDL` (`FB 80`).
2. Uploads all 36 REXX, ISPF panel, JCL, and DDL members.
3. Installs the one-command launcher `TRDRGO` as `'SYS1.VS01.TSO.CLIST(TRADER)'` (omit `--cmd-dsn` to skip).
4. Submits `CRDB2` (creates Db2 13 tables via `DSNREXX`) and `BIGBANG` (populates the 122,500-sector galaxy).

> **Tip:** To deploy code updates without re-running DDL or Big Bang, simply omit `--run-ddl --run-bigbang`.

### Option B: One-Command z/OSMF Deploy
```sh
python zos/tools/deploy_zosmf.py --host 10.10.13.2 --port 10443 --user SCOTT \
  --run-ddl --run-bigbang
```

### Option C: Manual Upload (FTP / `IND$FILE` / Zowe)
1. Submit `zos/jcl/ALLOC.jcl` to allocate `TRADER.EXEC`, `TRADER.ISPPLIB`, `TRADER.JCLLIB`, and `TRADER.DDL`.
2. Upload members in ASCII/text mode (stripping file extensions):
   - `zos/exec/*.rexx` → `TRADER.EXEC(<member>)`
   - `zos/panels/*.panel` → `TRADER.ISPPLIB(<member>)`
   - `zos/jcl/*.jcl` → `TRADER.JCLLIB(<member>)`
   - `zos/ddl/TRADER.sql` → `TRADER.DDL(TRADER)`
3. Submit `'TRADER.JCLLIB(CRDB2)'` (expect `RC=0000`, `OK=41 ERR=0`).
4. Submit `'TRADER.JCLLIB(BIGBANG)'` (expect `RC=0000`, populates 122,500 sectors).

---

## Multi-User RACF & Db2 Setup

Run these once as `IBMUSER` (or a RACF `SPECIAL` administrator) so any TSO user can play MVS Trader:

### 1. Allow All Users to Read `TRADER.*` Datasets
```text
ADDGROUP TRADER OWNER(IBMUSER)
CONNECT SCOTT GROUP(TRADER) AUTH(CREATE)
ADDSD 'TRADER.**' UACC(READ) OWNER(TRADER)
PERMIT 'TRADER.**' ID(SCOTT) ACCESS(ALTER)
SETROPTS GENERIC(DATASET) REFRESH
```
*(Replace `SCOTT` with whichever userid maintains the `TRADER.*` datasets.)*

### 2. Allow Authenticated Users to Connect to Db2 (`DBD1`) via `DSNREXX`
If non-admin users receive `SQLCODE=-924` on `CONNECT DBD1`, RACF's `DSNR` class is restricting RRSAF access. Check the profile name with `RLIST DSNR *` (typically `DBD1.*` on ADCD), then permit all authenticated RACF users (`ID(*)`):
```text
PERMIT DBD1.* CLASS(DSNR) ID(*) ACCESS(READ)
SETROPTS RACLIST(DSNR) REFRESH
```
If users then see `SQLCODE=-922`, also grant the `DSNREXX` plan in Db2 (via SPUFI):
```sql
GRANT EXECUTE ON PLAN DSNREXCS TO PUBLIC;
```

---

## Launching MVS Trader

### From Any ISPF Command Line or TSO `READY` (with `TRDRGO` installed)
```text
TSO TRADER
```
Or from ISPF Option 6 / TSO `READY`:
```text
TRADER
TRADER NOTITLE
TRADER SCOTT NOTITLE
TRADER SSID(DBDG)
```

### Without Installing `TRDRGO` into a System CLIST Library
From ISPF Option 6:
```text
ALTLIB ACTIVATE APPLICATION(EXEC) DATASET('TRADER.EXEC')
%TRADER
```

### Optional: Add Option `T` to the ISPF Primary Option Menu
In your site `ISPPLIB` (e.g. `VS01.ISPF.PANELS(ISR@PRIM)` and `ISR@SCND` ahead of `ISP.SISPPENU`):
1. Add a menu line in `)AREA SAREA39`:
   ```text
   T   TRADER        TRADER Space trading game
   ```
2. Add the selection entry in `)PROC` inside `&ZSEL = TRANS(...)`:
   ```text
   T,'CMD(%TRADER)'
   ```
> **Mod-2 Tip:** Type `PFSHOW OFF` on any ISPF command line to hide the bottom 2-line PF-key bar and gain 2 extra rows of menu/screen space (PF keys remain active).

---

## Automated World Ticks (`TRDRTICK`)

`TRDRTICK` advances the galaxy economy, moves the Wandering Starport, runs planet passive production, and posts Galactic News updates.

### Option 1: Started Task (`S TRDRTICK`) + Hourly JES2 Timer (Recommended)
1. Copy `zos/jcl/TRDRTICK.proc` into your site PROCLIB (check `$D PROCLIB` on the console — e.g. `K2.PROCLIB(TRDRTICK)` or `USER.Z31A.PROCLIB(TRDRTICK)`).
2. Define a RACF `STARTED` profile (as `IBMUSER`):
   ```text
   RDEFINE STARTED TRDRTICK.* STDATA(USER(SCOTT))
   SETROPTS RACLIST(STARTED) REFRESH
   ```
3. Test manually on the operator console:
   ```text
   S TRDRTICK
   ```
   Verify `RC=0000` and `TRD002I TICK n OK - WANDERER SEC ...` in `SYSTSPRT`.
4. Schedule hourly via JES2 automatic command (on the console, and add to `JES2PARM` to persist across IPLs):
   ```text
   $TA,I=3600,'$VS,''S TRDRTICK'''
   ```
   *(List active JES2 auto-commands anytime with `$TA,ALL`; cancel with `$CAn`.)*

### Option 2: Batch Job
Submit `'TRADER.JCLLIB(TRDRTICK)'` manually, via your job scheduler, or via Db2's Administrative Task Scheduler (`SYSPROC.ADMIN_TASK_ADD`).

---

## Development & Static Validation
Before deploying changes to `zos/`, run the built-in static checker (verifies `<= 80` col line widths, IBM `DSNREXX` `S1`–`S100`/`C1`–`C100` naming, `RANDOM()` span `<= 100000`, ISPF adjacent-attribute checks, and JCL structure):
```sh
python zos/tools/check_zos.py
```

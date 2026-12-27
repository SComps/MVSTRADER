# MVS Trader for z/OS 3.1 (Native ISPF + Db2 13)

A 100% native **z/OS 3.1** port of MVS Trader using **IBM TSO/E REXX**, **ISPF Dialog Manager** (including `AREA(DYNAMIC)` and `TBDISPL`), and **Db2 13 (`DSNREXX`)** — zero BREXX/370 or system-library modifications required.

## Highlights vs. MVS 3.8J Edition
- **Db2 13 (`DBD1`) Relational Backend:** 11 tables in implicit UTS (`TRDRDB`) with indexes and row-level locking (`GRANT ... TO PUBLIC`).
- **Fast Big Bang:** Populates all 122,500 sectors, Sol / Earth / Solar System Safe Zone, ~30k ports, ~6k planets, 6 NPCs, and the Cabal Stronghold (`85085`) directly into Db2.
- **Instant SQL Queries:** 3×3 mini-map (`LEFT JOIN`), `TBDISPL` Scanner, Hall of Fame (`ORDER BY`), My Planets, and `TRDRTICK` passive planet production each execute as a single indexed SQL query.
- **Zero-Touch ISPF `LIBDEF`:** Dynamically attaches `TRADER.ISPPLIB` on entry and releases it on exit (`TRTITLE` renders Keldin's 24×80 title card in full color via `AREA(DYNAMIC)`).
- **Full v2.0 Gameplay:** Supply/Demand port pricing + 3-round haggling, Harry Mudd's Sol Casino, Planet Productivity + Take All + Destroy, Galactic Bank (savings/loans/bounty hunter), Ship Armor + 25% Salvage + Rogue Mercenaries + Cabal Stronghold, Offline Subspace Mailbox, Remote Port Intel, Command Stacking (`;`), Replay, and Db2-backed Macros.

---

## Quick Setup on z/OS 3.1 ADCD (`DBD1`)

### Option A: One-Command z/OSMF Deploy (Recommended)
Requires only Python 3 (standard library, no Zowe CLI needed):
```sh
python zos/tools/deploy_zosmf.py --host 10.10.13.2 --port 10443 --user IBMUSER --run-ddl --run-bigbang
```
This prompts securely for your password, allocates `TRADER.EXEC`, `TRADER.ISPPLIB`, `TRADER.JCLLIB`, and `TRADER.DDL`, uploads all 34 members, creates the Db2 13 tables (`CRDB2`), and runs the Big Bang (`BIGBANG`).

### Option B: Manual Upload (FTP / `IND$FILE` / Zowe)
### 1. Allocate Target PDSEs
Submit `zos/jcl/ALLOC.jcl` to create:
- `TRADER.EXEC` (FB 80 PDSE)
- `TRADER.ISPPLIB` (FB 80 PDSE)
- `TRADER.JCLLIB` (FB 80 PDSE)
- `TRADER.DDL` (FB 80 PDSE)

### 2. Upload Source Members (ASCII / Text Mode)
Upload via FTP, `IND$FILE`, or Zowe CLI (stripping file extensions):
- `zos/exec/*.rexx` → `TRADER.EXEC(<member>)`
- `zos/panels/*.panel` → `TRADER.ISPPLIB(<member>)`
- `zos/jcl/*.jcl` → `TRADER.JCLLIB(<member>)`
- `zos/ddl/TRADER.sql` → `TRADER.DDL(TRADER)`

### 3. Create Db2 13 Database & Tables (`DBD1`)
Edit `DB2V13.*` / `DSNTEP13` in `TRADER.JCLLIB(CRDB2)` if your ADCD uses a different Db2 level/SSID, then submit:
```text
SUBMIT 'TRADER.JCLLIB(CRDB2)'
```

### 4. Run the Big Bang
```text
SUBMIT 'TRADER.JCLLIB(BIGBANG)'
```

### 5. Play Under ISPF!
From ISPF Option 6 (or any ISPF command line with `TSO`):
```text
ALTLIB ACTIVATE APPLICATION(EXEC) DATASET('TRADER.EXEC')
%TRADER
```
Options:
- `%TRADER` — Play as your current TSO userid with Keldin's title screen
- `%TRADER NOTITLE` — Skip the startup title screen
- `%TRADER SCOTT NOTITLE` — Play as `SCOTT`, skip title screen
- `%TRADER SSID(DBDG)` — Connect to a different Db2 subsystem (default: `DBD1`)

### 6. Schedule World Ticks (`TRDRTICK`)
Submit `TRADER.JCLLIB(TRDRTICK)` manually, via your JES2/job scheduler, or register it in Db2's **Administrative Task Scheduler** (`SYSPROC.ADMIN_TASK_ADD`).

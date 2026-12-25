# Installing MVS Trader (MVS 3.8J / TK5 Update 6)

## Requirements
- **MVS 3.8J** (TK5 Update 6 or MVS/CE) with **BREXX/370 3.1.2+** and **RECV370**
- **~210 cylinders** of free 3390 DASD for `TRADER.UNIVERSE` (VSAM KSDS)
  - A dedicated 3390-1 volume named `TRADER` is recommended and auto-detected by the installer if mounted.

---

## Step 1: Upload the Release Package to MVS

Download **`MVSTRADER-Release.zip`** from the [GitHub Releases](https://github.com/SComps/MVSTRADER/releases) page and extract it. Choose **Method 1** or **Method 2** below.

### Method 1: 3270 `IND$FILE` (No Hercules Console Access Required)

1. In TSO (or RFE `3.2`), allocate two sequential datasets under your HLQ:
   - `<HLQ>.TRADER.XMIT` — `DSORG=PS, RECFM=FB, LRECL=80, BLKSIZE=3120, SPACE=(TRK,(40,15))`
   - `<HLQ>.TRADER.INSTALL.REXX` — `DSORG=PS, RECFM=FB, LRECL=80, BLKSIZE=3120, SPACE=(TRK,(5,5))`
   *(Tip: If you have access to ASCII card reader `000C`, you can edit `UPLOAD.jcl` and submit it to allocate both datasets and load `INSTALL.rexx` automatically.)*

2. Upload `TRADER.INSTALL.XMIT` to `'<HLQ>.TRADER.XMIT'` in **BINARY** mode (no ASCII/EBCDIC translation, no CRLF conversion):
   ```text
   PUT TRADER.INSTALL.XMIT '<HLQ>.TRADER.XMIT' (BINARY)
   ```

3. Upload `INSTALL.rexx` to `'<HLQ>.TRADER.INSTALL.REXX'` in **TEXT/ASCII** mode (with ASCII→EBCDIC translation and CRLF).

4. If your MVS userid/password is not `HERC01` / `CUL8TR`, edit `SYSUID` and `UIDPWD` near the top of `'<HLQ>.TRADER.INSTALL.REXX'`.

### Method 2: Hercules TK5 EBCDIC Card Reader (`010C` / `localhost:3506`)

1. For stock TK5 Update 6 (`HERC01` / `CUL8TR`, `VOLSER=TSO001`) — no Python required:
   - **Windows `cmd.exe` / Linux / macOS:**
     ```sh
     ncat --send-only localhost 3506 < UPLOAD_BOTH.ebcdic
     ```
   - **Windows PowerShell:**
     ```powershell
     cmd /c "ncat --send-only localhost 3506 < UPLOAD_BOTH.ebcdic"
     ```
   - **Hercules console directly:**
     ```text
     devinit 010c UPLOAD_BOTH.ebcdic ebcdic eof
     ```

   Need a different `USER`, `PASSWORD`, `HLQ`, or `VOLSER`? (Requires Python 3):
   ```sh
   python submit_tk5.py --user MYUSER --password MYPASS --hlq MYUSER --volser WORK01 --send
   ```

2. Confirm job `TRDRUPLD` finishes with `CC=0` on the MVS console.

---

## Step 2: Run the Interactive 3270 Installer

From the TSO `READY` prompt:
```text
RX '<HLQ>.TRADER.INSTALL.REXX'
```

1. Verify the source XMIT and target PDS names (`TRADER.SOURCE`, `TRADER.JCLLIB`, `TRADER.CMDPROC`).
2. Select your `UNIT`, dataset `VOLUME`, and VSAM `VOLUME` (press `PF2` to list mounted volumes and free space).
3. Confirm to submit single-job `TRDRINST`, which unpacks all libraries and installs:
   - `SYS2.CMDPROC(TRADER)` — TSO command wrapper
   - `SYS2.PROCLIB(TRDRTICK)` — World simulation Started Task
4. Press `ENTER` once `TRDRINST` completes to update `TRADER.JCLLIB(UNIVCR)` with your VSAM volume.
5. Answer `Y` to run **Big Bang** (`UNIINIT`) for a brand-new universe (122,500 sectors; takes ~10–15 minutes depending on host speed), or `N` when upgrading code over an existing `TRADER.UNIVERSE`.

---

## Step 3: Play!

From TSO `READY`:
```text
TRADER                  /* play as your current TSO userid */
TRADER NOTITLE          /* skip the startup title screen */
TRADER SCOTT            /* play as userid SCOTT */
TRADER SCOTT NOTITLE    /* play as SCOTT, skip title screen */
TRADER HELP             /* show command usage */
```

---

## Optional Setup

### World Simulation Started Task (`TRDRTICK`)
Run from the MVS operator console:
```text
/S TRDRTICK                       (hourly ticks - default)
/S TRDRTICK,MODE=EVERY,VAL=240    (every 4 hours)
/S TRDRTICK,MODE=AT,VAL=0200      (nightly at 02:00)
/S TRDRTICK,MODE=ONCE             (run 1 tick immediately and exit)
/P TRDRTICK                       (clean shutdown)
```

### ISPF Games Menu Panel (`GAMES`)
Installs a standalone `GAMES` panel into `SYS2.ISP.PLIB` without modifying `ISR@PRIM`:
```text
SUBMIT 'TRADER.JCLLIB(INSTPANL)'
```
Launch from ISPF Option 6:
```text
ISPEXEC SELECT PANEL(GAMES)
```
Or directly from TSO `READY`:
```text
ISPSTART PANEL(GAMES)
```

### Dedicated 3390-1 `TRADER` DASD Volume (Hercules TK5)
To keep `TRADER.UNIVERSE` on its own volume:

1. Create a 3390-1 volume with a valid MVS VTOC using `dasdload` (do **not** use `dasdinit64`, which omits Format-4/5 VTOC DSCBs):
   ```powershell
   "TRADER 3390-1 *" | Set-Content -Encoding Ascii trader.ctl
   dasdload -a -lfs trader.ctl dasd/trader.294
   ```
2. Add the device to `conf/tk5.cnf`:
   ```text
   0294 3390 dasd/trader.294 cu=3990
   ```
3. To auto-mount `TRADER` at IPL, add an entry to `SYS1.PARMLIB(VATLST00)`:
   ```text
   TRADER,0,2,3390    ,N        MVS TRADER UNIVERSE
   ```
   (Or vary/mount dynamically from the MVS console: `/V 294,ONLINE` then `/M 294,VOL=(SL,TRADER),USE=PRIVATE`.)

### Multi-User / RAKF Security Setup (TK5)
By default on TK5, only `ADMIN` users (`HERC01`/`HERC02`) can access the `TRADER.*` datasets. To allow non-admin users (group `USER`, e.g. `HERC03`/`HERC04`) to play:

1. Edit **`SYS1.SECURE.CNTL(PROFILES)`** and add the following entries aligned to the column ruler at the top of the member (Class cols 1–8, Resource cols 10–53, Group cols 55–62, Access cols 64–70):
   ```text
   DATASET  TRADER.SOURCE*                               USER     READ
   DATASET  TRADER.UNIVERSE*                             USER     UPDATE
   ```
   *(Using `TRADER.UNIVERSE*` covers the VSAM KSDS cluster as well as `.DATA` and `.INDEX`. Add matching lines for any other non-admin groups if used.)*

2. Reload the in-core RAKF profile table from the MVS operator console:
   ```text
   /S RAKFPROF
   ```

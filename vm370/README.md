# MVS Trader for VM/370 Community Edition (CMS)

Native **VM/370 Community Edition (V1 R1.2)** CMS + BREXX/370 full-screen 3270 port of **MVS Trader**, preserving the classic TK5 look and feel while incorporating the v2.1 gameplay enhancements and multi-user support via a dedicated VM/370 Service Virtual Machine (`TRDRSRV`).

---

## Features

- **Native Full-Screen 3270 UI** (`FSVARS` / `FSDATA` / `FSEWRITE`):
  - Full-color 24×80 **Keldin Title Card** (`TRTITLE`, skip with `TRADER NOTITLE`).
  - Automatic **Model 2 (24×80)** and **Model 4 (43×80)** detection via `ROWS`.
  - Centered 3×3 sector minimap with **`!` hostile/rogue alert** indicator and **Free Holds** display.
  - Inline command stacking (`;`), `REPLAY`, custom `MACRO`s, and `PF1` Help.
- **v2.1 Gameplay Enhancements**:
  - **Multi-Round Tactical Combat** (`TRCOMBAT`): interactive battle loop against rogue/mercenary fighters and NPCs with **Attack**, **Defend**, **Bribe**, **Warp Boot**, and **Retreat** options, plus custom fighter/credit allocation each round.
  - **50 Persistent NPC Ships**: 25 roam the wider galaxy while 25 actively patrol near active players.
  - **Quick Trade**: `QS` (Quick Sell all cargo) and `QB` (Quick Buy max profitable commodity) right from the main bridge.
  - **Black-Hole Auto-Dodge Autopilot** (`A <sector>` or `A <bookmark>`): automatically routes around black holes without aborting.
  - **Galactic Intel & Discovery** (`TRGALAXY`): `FIND` (nearest port buying/selling a commodity), `RADAR` (nearby NPCs & players), `WHO` (active pilots), News, Scores, Bookmarks, My Planets, Teams, Mail, and Intel.
- **Multi-User VM/370 Architecture** (`TRIO` + `TRDRSRV`):
  - **Single-User Mode** (zero config): automatically uses local `A`-disk `EXECIO` direct random-access files (`TRSEC DATA` 80-byte fixed records for O(1) sector seeks).
  - **Multi-User Mode** (automatic detection): when the disconnected Service Virtual Machine `TRDRSRV` is logged on (`CP QUERY USER TRDRSRV`), `TRIO` transparently routes all reads/writes via VM/370 virtual spool RPC (`PUNCH` → `READCARD`) to `TRDRSRV`, which owns the shared galaxy minidisk `R/W`, serializes all transactions atomically, and runs automatic hourly `TRDRTICK` world simulation.

---

## Quick Start (Single-User on VM/370 CE)

### 1. Deploy the 13 CMS EXECs via Hercules Card Reader (`000C`)

With VM/370 CE running under Hercules (HTTP console enabled on port `8038`):

```bash
python vm370/tools/deploy_vm370.py --http-host 127.0.0.1 --http-port 8038 --user CMSUSER
```

This builds a card deck (`USERID CMSUSER` + `READ` control cards) of all 13 EXECs, mounts it on `000C`, and issues `/START 00C` so CP spools them directly into `CMSUSER`'s virtual reader.

### 2. Receive the EXECs, Run the Big Bang, and Play

Log on to `CMSUSER` via TN3270 (`127.0.0.1:3270`) and enter:

```text
READCARD * * A
UNIINIT
TRADER
```

- `UNIINIT` generates the full **350×350** galaxy (**122,500 sectors**, Sol/Earth/Starport, ~30,000 ports, ~6,000 planets, Cabal Stronghold at Sector `85085`, and 50 NPCs) — matching the TK5 and z/OS editions — with **5-row band sharding** (`TRPRT01`–`TRPRT70`, `TRPLN01`–`TRPLN70`) so every move and lookup stays sub-second.
- For a quick **100×100** (`10,000`-sector) test galaxy (~19 seconds), run `UNIINIT SMALL`.
- To run a manual world simulation tick (Wanderer movement, Cabal regen, planet production, 50 NPC patrols, port price drift, bank interest, news), run:
  ```text
  TRDRTICK
  ```

---

## Multi-User Setup (`TRDRSRV` Service Virtual Machine)

Because CMS minidisks cannot be safely written concurrently by multiple virtual machines, multi-user play uses a standard VM/370 **Service Virtual Machine (SVM)** pattern:

1. **Add `TRDRSRV` to your VM/370 CP Directory (`DMKRIO` / `DIRECT`)** with a dedicated `191` minidisk (e.g., 10–20 cylinders of 3350 for 10,000 sectors, or 40+ cylinders for `UNIINIT FULL`):

   ```text
   USER TRDRSRV TRDRPASS 4M 4M G
    IPL CMS
    CONSOLE 009 3215
    SPOOL 00C 2540 READER *
    SPOOL 00D 2540 PUNCH A
    SPOOL 00E 1403 A
    LINK MAINT 190 190 RR
    LINK MAINT 19E 19E RR
    MDISK 191 3350 <start_cyl> 20 <volser> MR ALL READ ALL
   ```

2. **Deploy all 13 EXECs to `TRDRSRV`** and initialize the galaxy:

   ```bash
   python vm370/tools/deploy_vm370.py --http-host 127.0.0.1 --http-port 8038 --user TRDRSRV
   ```

   Log on to `TRDRSRV` once and run:

   ```text
   READCARD * * A
   UNIINIT
   ```

3. **Create `PROFILE EXEC A` on `TRDRSRV`** so it starts the server automatically when autologged:

   ```rexx
   /* PROFILE EXEC for TRDRSRV */
   'TRDRSRV'
   ```

4. **Disconnect / Autolog `TRDRSRV`**:

   From `OPERATOR` (or Hercules console):
   ```text
   AUTOLOG TRDRSRV TRDRPASS
   ```
   Or while logged on to `TRDRSRV`, run `TRDRSRV` and press `#CP DISC`.

5. **Give Players Read-Only Access to the EXECs**:

   In each player's `PROFILE EXEC` (or manually):
   ```text
   CP LINK TRDRSRV 191 291 RR
   ACCESS 291 T
   TRADER
   ```
   `TRIO` automatically detects that `TRDRSRV` is logged on and routes all game state reads/writes to `TRDRSRV` over virtual spool RPC.

---

## File Layout

| File | Purpose |
| :--- | :--- |
| `vm370/exec/TRADER.exec` | Main full-screen 3270 bridge, navigation, minimap, autopilot, scanner, `QS`/`QB`, macros, help |
| `vm370/exec/TRTITLE.exec` | Full-color 24×80 Keldin 3270 title screen |
| `vm370/exec/TRIO.exec` | Unified storage & multi-user `TRDRSRV` spool-RPC engine + local `EXECIO` fallback |
| `vm370/exec/TRENV.exec` | Native VM/370 R6/CE session variable store (`TRENV DATA A`, replaces VM/SP `GLOBALV`) |
| `vm370/exec/TRDRSRV.exec` | Disconnected multi-user Service Virtual Machine + automatic hourly `TRDRTICK` |
| `vm370/exec/UNIINIT.exec` | Galaxy generator (`350×350` = 122,500 sectors default with 5-row band sharding, `UNIINIT SMALL` for `100×100`) |
| `vm370/exec/TRDRTICK.exec` | World simulation tick (Wanderer, Cabal, planets, 50 NPCs, ports, bank, news) |
| `vm370/exec/TRPORT.exec` | Starport trading, buy/sell, quick-trade helpers |
| `vm370/exec/TRPLANET.exec` | Planet colonization, landing, production, genesis torpedoes |
| `vm370/exec/TRBANK.exec` | Galactic Bank deposits, withdrawals, interest, gambling |
| `vm370/exec/TRSHIP.exec` | Shipyard upgrades (hulls, holds, fighters, armor, mines, nukes, boots) |
| `vm370/exec/TRCOMBAT.exec` | Multi-round tactical combat (Attack, Defend, Bribe, Warp Boot, Retreat) |
| `vm370/exec/TRGALAXY.exec` | Galactic Hub: News, Scores, Bookmarks, My Planets, Teams, Mail, Intel, `FIND`, `RADAR`, `WHO` |
| `vm370/tools/check_vm370.py` | Static validator (80-column card check, BREXX/VM370 compatibility checks) |
| `vm370/tools/deploy_vm370.py` | Automated Hercules `000C` card-reader deployer |
| `vm370/tools/test_vm370.py` | Automated live TN3270 end-to-end test suite |

---

## Development & Testing

```bash
# Static validation (must report 0 issues)
python vm370/tools/check_vm370.py

# Deploy to CMSUSER via Hercules HTTP API
python vm370/tools/deploy_vm370.py --http-host 127.0.0.1 --http-port 8038 --user CMSUSER

# Run automated live TN3270 end-to-end test suite against 127.0.0.1:3270
python vm370/tools/test_vm370.py --readcard
```

# MVS Trader

A TradeWars-inspired 3270 full-screen space trading and strategy game written in **BREXX/370 3.1.2** for **MVS 3.8J** (TK5 Update 6 / MVS/CE).

## Features
- **122,500-sector galaxy** (350×350 grid) stored in a single VSAM KSDS (`TRADER.UNIVERSE`)
- **Federation Safe Zone & Solar System** — Earth & Sol Starport in Sector 5 plus Mercury through Callisto, free of hostile NPCs, black holes, and player aggression
- **Iconic 3×3 tactical mini-map** (`@` Planet, `P` Port, `$` Lottery, `B` Black Hole, `*` Owned) with automatic **Model-4 (43×80)** live Galactic News & Bookmarks dashboard
- **Menu-driven Port Trading** (`TRPORT`) with dynamic supply/demand pricing, smooth 3-round haggling, one-key Auto-Sell (`PF4`), Auto-Buy Max (`PF5`), Bank shortcut (`PF6`), and **Harry Mudd's Casino** (`PF7` at Sol Starport)
- **Menu-driven Planet Control** (`TRPLANET`) with resource transfers, **Planet Productivity investment** (`PF7`), one-key **Take All** (`PF8`), **Planet Destruction** (`PF9`), cargo upgrades, defense postures, and **Planetary Invasions** (fighters & nukes)
- **Galactic Central Bank** (`TRBANK`) with safe savings (+2%/tick), compounding loans (+8%/tick), credit scores, and overdue bounty hunters
- **Shipyard & Tactical Systems** (`TRSHIP`) with 5 hull classes, **Ship Armor**, Fighters, Mines, Genesis Devices, Nukes, Warp Boots, deployable Sector Defenses, **25% Combat Salvage**, and **Rogue Mercenaries**
- **Hop-by-hop Autopilot** with hazard detection, `FMTLIST` Scanner line commands (`S`/`M`/`G`), and named **Sector Bookmarks** (`A <name>`)
- **Command Stacking (`;`)**, automatic action history **`REPLAY`**, and persistent **VSAM Macros** (`PF10` / `@name <reps>`)
- **Galactic Network Hub** (`TRGALAXY`) with News, Hall of Fame Leaderboard, Bookmarks, My Planets, Corporations/Teams, **Offline Subspace Mailbox & Player/Team Comms**, and **Remote Port Intel**
- **World Simulation Started Task (`TRDRTICK`)** using native `STCSTOP()`, `WAIT()`, and `WTO()` — relocates *The Wanderer* planet, maintains the conquerable **Cabal Stronghold** (Sector 85085), grows player planet production, patrols NPC ships, drifts port markets, accrues bank/loan interest, and posts Galactic News
- **TSO & ISPF Integration** — REXX-wrapped `TRADER` command and optional standalone `GAMES` ISPF panel (`SYS2.ISP.PLIB`)

## Quick Start
1. Download **`MVSTRADER-Release.zip`** from the [GitHub Releases](https://github.com/SComps/MVSTRADER/releases) page.
2. Follow [docs/INSTALL.md](docs/INSTALL.md) (supports both **3270 `IND$FILE`** and **Hercules TK5 EBCDIC Card Reader `010C`**).
3. Read [docs/PLAYER_MANUAL.md](docs/PLAYER_MANUAL.md) (or press `PF1` in-game) for controls, trading, macros, and strategy.

## Repository Layout
```text
├── INSTALL.rexx            Interactive 3270 FSS installer (single-job TRDRINST)
├── source/                 TRADER.SOURCE (VB 256 / 1024) — game & STC BREXX modules
│   ├── TRADER.rexx         Main loop, 3x3 mini-map, scanner, autopilot, macros
│   ├── TRTITLE.rexx        Startup 3270 title screen (by Keldin)
│   ├── TRPORT.rexx         Port Trading Terminal & haggling
│   ├── TRPLANET.rexx       Planet Control & Planetary Invasion
│   ├── TRBANK.rexx         Galactic Central Bank (savings & loans)
│   ├── TRSHIP.rexx         Shipyard, Armory, Genesis & Sector Defenses
│   ├── TRGALAXY.rexx       News, Hall of Fame, Bookmarks, My Planets, Teams
│   ├── TRSECTOR.rexx       Sector hazards, lottery & combat helpers
│   ├── CHKSECT.rexx        Sector entry checks, NPC/defense encounters
│   ├── UNIINIT.rexx        Universe Big Bang generator (VSAMIO INSERT)
│   └── TRDRTICK.rexx       World simulation MVS Started Task
├── jcllib/                 TRADER.JCLLIB (FB 80 / 8000) — VSAM, STC & panel JCL
├── cmdproc/                TRADER.CMDPROC (FB 80 / 8000) — TRADER REXX wrapper
├── ispplib/                Optional standalone ISPF GAMES panel (SYS2.ISP.PLIB)
├── docs/                   Installation guide & Player Manual
└── tools/                  Reproducible release builder, REXX checker & TK5 uploader
```

## Building a Release from Source
Requires Python 3 (standard library only, no third-party packages):
```sh
python tools/build_release.py
```
This validates all REXX files (`tools/check_rexx.py`) and generates `Release/MVSTRADER-Release.zip` along with `TRADER.INSTALL.XMIT` and `UPLOAD_BOTH.ebcdic`.

## Contact & License
- Contact: `westdalefarmer@gmail.com` or **ScottJ** on Discord.
- License: [MIT](LICENSE)

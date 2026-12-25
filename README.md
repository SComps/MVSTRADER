# MVS Trader

A TradeWars-inspired 3270 full-screen space trading and strategy game written in **BREXX/370** (3.1.2) for **MVS 3.8J** (TK5 Update 6 / MVS/CE).

## Features
- **122,500-sector galaxy** (350×350 grid) stored in a single VSAM KSDS (`TRADER.UNIVERSE`)
- **Iconic 3×3 tactical mini-map** (`@` Planet, `P` Port, `$` Lottery, `B` Black Hole, `*` Owned) and automatic **Mod-4 (43×80)** live Galactic News & Bookmarks dashboard
- **Menu-driven Port Trading** (`TRPORT`) with one-key Auto-Sell (`PF4`), Auto-Buy (`PF5`), and interactive haggling
- **Menu-driven Planet Control** (`TRPLANET`) with resource transfers, cargo upgrades, defense postures, and **Planetary Invasions** (fighters & nukes)
- **Galactic Central Bank** (`TRBANK`) with safe savings (+2%/tick) and compounding loans (+8%/tick) backed by a credit score
- **Shipyard & Tactical Systems** (`TRSHIP`) with 5 hull classes, Fighters, Mines, Genesis Devices, Nukes, Warp Boots, and deployable Sector Defenses
- **Hop-by-hop Autopilot** with hazard detection and named **Sector Bookmarks** (`A <name>`)
- **Command Stacking (`;`)**, automatic action history **`REPLAY`**, and persistent **VSAM Macros** (`PF10` / `@name <reps>`)
- **Galactic Network Hub** (`TRGALAXY`) with News, Hall of Fame Leaderboard, Bookmarks, My Planets, and Corporations/Teams
- **World Simulation Started Task (`TRDRTICK`)** using native `STCSTOP()`, `WAIT()`, and `WTO()` — relocates *The Wanderer* planet, moves NPC fighter patrols, shifts port prices/stock, accrues bank/loan interest, and dispatches bounty hunters for overdue loans

## Installing

Grab **`Release/MVSTRADER-Release.zip`** and see `Release/README.txt` inside for step-by-step instructions covering both:
1. **3270 `IND$FILE`** (no Hercules console access required)
2. **Hercules TK5 EBCDIC Card Reader (`010C` / port `3506`)** using `ncat` or `devinit`

## Source Layout
- `source/` (`TRADER.SOURCE`) — `TRADER`, `TRPORT`, `TRPLANET`, `TRBANK`, `TRSHIP`, `TRGALAXY`, `TRSECTOR`, `CHKSECT`, `UNIINIT`, `TRDRTICK`
- `jcllib/` (`TRADER.JCLLIB`) — `UNIVCR`, `DELVSAM`, `SETCMD`, `TRDRTICK`, `INSTSTC`
- `cmdproc/` (`TRADER.CMDPROC`) — `TRADER` (REXX TSO command wrapper)
- `INSTALL.rexx` — interactive 3270 FSS installer (single-job `TRDRINST`)

Contact: `westdalefarmer@gmail.com` or ScottJ on Discord.

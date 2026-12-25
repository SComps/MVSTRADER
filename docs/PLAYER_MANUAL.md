# MVS Trader — Player Manual

MVS Trader is a TradeWars-inspired 3270 full-screen space trading and strategy game set in a **350 × 350 galaxy** (122,500 sectors). It supports both **Model-2 (24×80)** and **Model-4 (43×80)** terminals — Model-4 automatically adds a live Galactic News feed and Bookmarks panel at the bottom of the main screen.

---

## Quick Controls & PF Keys

| Key / Command | Action |
|---|---|
| `1`–`9` (numpad layout) | Move to adjacent sector (`8`=North, `2`=South, `4`=West, `6`=East, `7/9/1/3`=Diagonals) |
| `M <sector>` | Move directly to an adjacent sector number |
| `PF1` / `HELP` | In-game Help screen |
| `PF3` / `Q` / `QUIT` | Save & Exit |
| `PF4` / `P` / `TRADE` | Dock at Port in current sector |
| `PF5` / `L` / `LAND` | Land on Planet in current sector |
| `PF6` / `SCAN` | Long-Range Scanner (`FMTLIST` — line commands `S`/`M`/`G` to move) |
| `PF7` / `A <target>` | Hop-by-hop Autopilot (`A 5`, `A 1 5`, or `A <bookmark>`) |
| `PF8` / `B` / `BANK` | Galactic Central Bank |
| `PF9` / `SHIP` | Shipyard, Armory, Black Market, Genesis & Sector Defenses |
| `PF10` / `MACRO` | Macro Manager (`@name <reps>` to run saved macros) |
| `PF11` / `GALAXY` | Galactic Network Hub (News, Hall of Fame, Bookmarks, My Planets, Teams, Subspace Comms, Remote Port Intel) |
| `MAIL` / `INTEL <sec>` | Open Subspace Comms / Query remote undefended port telemetry |
| `GAMBLE` | Harry Mudd's Klin Zha Spindles Casino (Sol Starport, Sector 5) |
| `REPLAY <n> <reps>` | Replay your last `<n>` moves/actions `<reps>` times |

### 3×3 Tactical Mini-Map Legend
- `@` — Planet
- `P` — Trading Port
- `$` — Galactic Lottery
- `B` — Black Hole
- `*` — Owned by you
- `.` — Empty space

---

## Federation Safe Zone (Solar System)
- **Sector 5 (`Row 1, Col 5`)** is home to **Earth** and **Sol Starport**.
- Sectors `1–10` and their immediate neighbors (`Row <= 2, Col <= 11`) form the **Federation Safe Zone**, populated with Solar System worlds (*Mercury, Venus, Mars, Jupiter, Saturn, Uranus, Neptune, Pluto, Titan, Europa, Ganymede, Callisto*).
- Inside the Safe Zone:
  - No non-player fighter patrols, bounty hunters, or black holes appear.
  - Players cannot deploy hostile sector defenses or claim Federation planets.

---

## Port Trading (`PF4`)
- Ports buy and sell three commodities: **Food**, **Equipment**, and **Material**.
- **Dynamic Supply/Demand Pricing:** Abundant port stock lowers prices (up to `-25%`), while depleted stock raises prices (up to `+25%`), rewarding exploration and private ports.
- **Quick-Trade keys:**
  - `PF4` — **Auto-Sell All** commodities the port is buying.
  - `PF5` — **Auto-Buy Max** of what the port is selling to fill free cargo holds.
  - `PF6` — Jump straight to the **Galactic Central Bank**.
  - `PF7` (at Sol Starport, Sector 5) — **Harry Mudd's Casino** (double-or-nothing Klin Zha Spindles).
- Selecting a specific commodity opens the **3-Round Haggle** screen where the merchant smoothly adjusts toward reasonable counter-offers (or walks away if insulted).

---

## Planets & Planetary Invasion (`PF5`)
- **Unclaimed / Owned Planets:** Transfer Food, Equipment, Material, Credits, Fighters, Mines, or Genesis Devices (`1`–`7`).
  - `PF4` — Claim or Rename planet (outside the Safe Zone).
  - `PF5` — Upgrade Cargo Holds (up to your hull class maximum).
  - `PF6` — Set Defense Posture (`OPEN`, `TOLL`, or `HOSTILE`).
  - `PF7` — **Invest Productivity:** Upgrade per-tick production for Food (`500 cr`, max `10`), Equipment (`700 cr`, max `20`), or Material (`100 cr`, max `30`). `TRDRTICK` automatically generates commodities on player-owned planets each tick.
  - `PF8` — **Take All:** Fills free holds starting with highest-value cargo (Equipment → Material → Food).
  - `PF9` — **Destroy Planet:** Outside the Safe Zone, requires ≥50 fighters (costs 30 fighters and draws an angry warning from Imperial Trade Command).
- **Hostile Planets:** Landing on another player's defended planet initiates **Planetary Invasion**, allowing you to assault with Fighters or launch a Nuke (notifying the previous owner via Subspace Mail).
- **The Wanderer:** A legendary resource-rich planet relocated periodically by `TRDRTICK` — watch the Galactic News feed for rumors of its coordinates!

---

## Galactic Central Bank (`PF8`)
- **Savings Account:** Safe from combat losses and earns **+2% interest** per `TRDRTICK` cycle.
- **Loans:** Borrow credits based on your **Credit Score** (`100–850`). Loans accrue **+8% interest** per tick.
  - Overdue > 12 ticks: account frozen until paid down.
  - Overdue > 20 ticks: the Bank dispatches a **Bounty Hunter** (`PLY_NPC5`) to track you down outside the Safe Zone!
  - `PF4` — Quick Payoff.

---

## Shipyard, Armor, Combat & Stronghold (`PF9`)
- **Ship Hulls:** Upgrade across 5 classes — *Shuttle*, *Scout*, *Merchant Freighter*, *Corvette*, and *Dreadnought* (increasing max holds, fighter capacity, and armor capacity).
- **Armory & Black Market:** Buy Fighters, Mines, **Ship Armor** (100 cr/pt; absorbs mine blasts and enemy fighter volleys first, and pays 5 Armor to retreat safely when out of fighters), **Genesis Devices**, **Nukes**, and **Warp Boots**.
- **25% Combat Salvage & Rogue Mercenaries:** Defeating an enemy ship salvages up to 25% of its cargo holds and goods. When a player is defeated, their orphaned sector defenses turn into **Rogue Mercenaries** hostile to everyone.
- **Cabal Stronghold (Sector 85085):** A fortified NPC invasion fleet maintained by `TRDRTICK`. Defeating it awards a **50,000 cr Imperial Commendation** and a Galactic News headline!
- **Deploy Sector Defenses:** Station Fighters and Mines in any sector outside the Safe Zone (blocking rival Remote Port Intel scans).

---

## Subspace Comms & Remote Port Intel (`PF11`)
- **Offline Subspace Mailbox:** Combat hits, planet captures, bounty hunter alerts, and player/team messages are delivered automatically at logon and via `PF11 -> 6` (or `MAIL`).
- **Remote Port Intel (`PF11 -> 7` or `INTEL <sec>`):** Query any sector's port inventory and prices remotely — unless hostile sector defenses jam telemetry.

---

## Command Stacking, Replay & Macros
- **Command Stacking (`;`):** Chain multiple commands on the `COMMAND ===>` line separated by `;`.
  - An empty segment (`;;`) acts as pressing `ENTER`.
  - You can include PF keys like `PF3`–`PF10` (e.g., `6;PF4;PF4;PF5;PF3;4`).
- **Auto-Recorded Replay:** MVS Trader remembers your last 40 commands. Type `REPLAY 6 5` to repeat your last 6 actions 5 times.
- **Persistent VSAM Macros (`PF10`):**
  - Save trade routes under a short name (or press `PF6` inside the Macro Manager to grab your most recent actions automatically).
  - Run any saved macro from the main screen with `@<name>` or `@<name> <reps>`.

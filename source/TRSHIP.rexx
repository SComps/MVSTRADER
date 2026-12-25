/* REXX */
/* SHIPYARD, WEAPONS, GENESIS DEVICES & SECTOR DEFENSES */
SHMSG = COPIES(' ', 75)
SHLEAVING = 0
DO WHILE SHLEAVING = 0
   CALL SHIPSCREEN
END
RETURN

SHIPSCREEN:
   CALL SHIP_STATS STRIP(SHIP)
   ADDRESS FSS
   CALL FSSCLOSE
   CALL FSSINIT
   CALL FSSTITLE 'SHIPYARD & TACTICAL SYSTEMS (' || ShipName || ')', #PROT
   CALL FSSTEXT 'Hull Class: ' || SH_CLASS, 3, 3, , #PROT + #YELLOW
   CALL FSSTEXT 'Credits: ' || STRIP(MONEY), 3, 45, , #PROT + #YELLOW
   CALL FSSTEXT 'Holds: ' || STRIP(HOLDS) || '/' || SH_MAXH, 4, 3, , #PROT + #WHITE
   CALL FSSTEXT 'Fighters: ' || STRIP(FIGHTERS) || '/' || SH_MAXF, 4, 24, , #PROT + #WHITE
   CALL FSSTEXT 'Armor: ' || STRIP(ARMOR) || '/' || SH_MAXA, 4, 52, , #PROT + #TURQ
   CALL FSSTEXT 'Mines: ' || STRIP(MINES) || '  Genesis: ' || STRIP(GENDEV) || '  Nukes: ' || STRIP(NUKES) || '  Boots: ' || STRIP(BOOTS) || '  AutoFee: ' || SH_AFEE, 5, 3, , #PROT + #GREEN

   CALL FSSTEXT '1. Upgrade Ship Hull (Scout / Freighter / Corvette / Dreadnought)', 8, 3, , #PROT + #WHITE
   CALL FSSTEXT '2. Buy Fighters (5 cr) / Mines (250 cr) / Armor (100 cr)', 9, 3, , #PROT + #WHITE
   CALL FSSTEXT '3. Buy Special Gear: Genesis (25k) / Nuke (15k) / Warp Boot (5k)', 10, 3, , #PROT + #WHITE
   CALL FSSTEXT '4. Launch Genesis Device (create a new planet in this sector)', 11, 3, , #PROT + #TURQ
   CALL FSSTEXT '5. Deploy Sector Defenses (station Fighters & Mines here)', 12, 3, , #PROT + #TURQ
   CALL FSSTEXT '6. Rename Ship', 13, 3, , #PROT + #WHITE

   CALL FSSTEXT 'Select option (1-6):', 16, 3, , #PROT + #GREEN
   CALL FSSFIELD 'ZSHSEL', 16, 25, 1, #YELLOW + #USCORE, ''
   CALL FSSTEXT '<ENTER> Select   <PFK03> Return to Ship Status', 22, 3, , #PROT + #PINK
   CALL FSSTEXT LEFT(SHMSG, 75), 24, 3, , #PROT + #YELLOW
   SHMSG = COPIES(' ', 75)
   CALL FSSCURSOR 'ZSHSEL'

   SK = FSSREFRESH()
   SSEL = STRIP(FSSFGET('ZSHSEL'))
   CALL FSSCLOSE

   SELECT
      WHEN SK = #PFK03 THEN SHLEAVING = 1
      WHEN SK = #ENTER THEN DO
         SELECT
            WHEN SSEL = '1' THEN CALL BUY_HULL
            WHEN SSEL = '2' THEN CALL BUY_COMBAT
            WHEN SSEL = '3' THEN CALL BUY_SPECIAL
            WHEN SSEL = '4' THEN CALL USE_GENESIS
            WHEN SSEL = '5' THEN CALL DEPLOY_DEF
            WHEN SSEL = '6' THEN CALL CHANGESHIPNAME
            OTHERWISE IF SSEL <> '' THEN SHMSG = 'Enter 1 to 6.'
         END
      END
      OTHERWISE NOP
   END
   RETURN

BUY_HULL:
   ADDRESS FSS
   CALL FSSINIT
   CALL FSSTITLE 'GALACTIC SHIPYARD - HULL UPGRADES', #PROT
   CALL FSSTEXT 'Your Credits: ' || STRIP(MONEY) || '   Current Hull: ' || SH_CLASS, 3, 3, , #PROT + #YELLOW
   CALL FSSTEXT 'No.  Class               Cost       MaxHolds  MaxFighters  AutoFee', 5, 3, , #PROT + #WHITE
   CALL FSSTEXT '1.   Scout Courier       100,000         300       20,000    15 cr', 7, 3, , #PROT + #GREEN
   CALL FSSTEXT '2.   Merchant Freighter  250,000       1,500       25,000    40 cr', 8, 3, , #PROT + #GREEN
   CALL FSSTEXT '3.   Strike Corvette     450,000         600       75,000    35 cr', 9, 3, , #PROT + #TURQ
   CALL FSSTEXT '4.   Imperial Dreadnght 1,200,000      1,000      250,000    75 cr', 10, 3, , #PROT + #YELLOW
   CALL FSSTEXT 'Purchase hull (1-4):', 13, 3, , #PROT + #GREEN
   CALL FSSFIELD 'ZHULL', 13, 25, 1, #YELLOW + #USCORE, ''
   CALL FSSTEXT '<ENTER> Purchase   <PFK03> Cancel', 22, 3, , #PROT + #PINK
   CALL FSSCURSOR 'ZHULL'
   HK = FSSREFRESH()
   HS = STRIP(FSSFGET('ZHULL'))
   CALL FSSCLOSE
   IF HK <> #ENTER | WORDPOS(HS, '1 2 3 4') = 0 THEN RETURN
   SELECT
      WHEN HS = '1' THEN DO ; HCOST = 100000 ; HNAME = 'Scout Courier' ; END
      WHEN HS = '2' THEN DO ; HCOST = 250000 ; HNAME = 'Merchant Freighter' ; END
      WHEN HS = '3' THEN DO ; HCOST = 450000 ; HNAME = 'Strike Corvette' ; END
      OTHERWISE DO ; HCOST = 1200000 ; HNAME = 'Imperial Dreadnought' ; END
   END
   IF STRIP(SHIP) = HS THEN DO
      SHMSG = 'You already pilot a ' || HNAME || '.'
      RETURN
   END
   IF STRIP(MONEY) < HCOST THEN DO
      SHMSG = 'You need ' || HCOST || ' credits for a ' || HNAME || '.'
      RETURN
   END
   MONEY = STRIP(MONEY) - HCOST
   SHIP = HS
   CALL UPDATEUSER
   CALL ADDNEWS STRIP(HANDLE) || ' commissioned a new ' || HNAME || '!'
   SHMSG = 'Congratulations! Commissioned ' || HNAME || '!'
   RETURN

BUY_COMBAT:
   CALL SHIP_STATS STRIP(SHIP)
   MAXF_BUY = MIN(MAX(0, SH_MAXF - STRIP(FIGHTERS)), TRUNC(STRIP(MONEY) / 5))
   MAXM_BUY = TRUNC(STRIP(MONEY) / 250)
   MAXA_BUY = MIN(MAX(0, SH_MAXA - STRIP(ARMOR)), TRUNC(STRIP(MONEY) / 100))
   ADDRESS FSS
   CALL FSSINIT
   CALL FSSTITLE 'ARMORY - FIGHTERS, MINES & SHIP ARMOR', #PROT
   CALL FSSTEXT 'Credits: ' || STRIP(MONEY) || '  Fighters: ' || STRIP(FIGHTERS) || '/' || SH_MAXF || '  Armor: ' || STRIP(ARMOR) || '/' || SH_MAXA, 4, 3, , #PROT + #YELLOW
   CALL FSSTEXT 'Buy Fighters (5 cr each, max ' || MAXF_BUY || '):', 7, 3, , #PROT + #GREEN
   CALL FSSFIELD 'ZBF', 7, 48, 8, #YELLOW + #USCORE, '0 '
   CALL FSSTEXT 'Buy Mines (250 cr each, max ' || MAXM_BUY || '):', 9, 3, , #PROT + #GREEN
   CALL FSSFIELD 'ZBM', 9, 48, 8, #YELLOW + #USCORE, '0 '
   CALL FSSTEXT 'Buy Armor (100 cr each, max ' || MAXA_BUY || '):', 11, 3, , #PROT + #GREEN
   CALL FSSFIELD 'ZBA', 11, 48, 6, #YELLOW + #USCORE, '0 '
   CALL FSSTEXT '<ENTER> Purchase   <PFK03> Cancel', 22, 3, , #PROT + #PINK
   CALL FSSCURSOR 'ZBF'
   CK = FSSREFRESH()
   BF = STRIP(FSSFGET('ZBF'))
   BM = STRIP(FSSFGET('ZBM'))
   BA = STRIP(FSSFGET('ZBA'))
   CALL FSSCLOSE
   IF CK <> #ENTER THEN RETURN
   IF BF = '' THEN BF = 0
   IF BM = '' THEN BM = 0
   IF BA = '' THEN BA = 0
   IF \DATATYPE(BF, 'W') | BF < 0 | \DATATYPE(BM, 'W') | BM < 0 | \DATATYPE(BA, 'W') | BA < 0 THEN DO
      SHMSG = 'Quantities must be whole numbers >= 0.'
      RETURN
   END
   IF BF = 0 & BM = 0 & BA = 0 THEN RETURN
   IF STRIP(FIGHTERS) + BF > SH_MAXF THEN DO
      SHMSG = 'Exceeds hull fighter capacity (' || SH_MAXF || ').'
      RETURN
   END
   IF STRIP(ARMOR) + BA > SH_MAXA THEN DO
      SHMSG = 'Exceeds hull armor capacity (' || SH_MAXA || ').'
      RETURN
   END
   COST = (BF * 5) + (BM * 250) + (BA * 100)
   IF COST > STRIP(MONEY) THEN DO
      SHMSG = 'Total cost (' || COST || ' cr) exceeds your credits.'
      RETURN
   END
   MONEY = STRIP(MONEY) - COST
   FIGHTERS = STRIP(FIGHTERS) + BF
   MINES = STRIP(MINES) + BM
   ARMOR = STRIP(ARMOR) + BA
   CALL UPDATEUSER
   SHMSG = 'Bought ' || BF || ' ftrs, ' || BM || ' mines, ' || BA || ' armor for ' || COST || ' cr.'
   RETURN

BUY_SPECIAL:
   ADDRESS FSS
   CALL FSSINIT
   CALL FSSTITLE 'BLACK MARKET - SPECIAL EQUIPMENT', #PROT
   CALL FSSTEXT 'Credits: ' || STRIP(MONEY), 3, 3, , #PROT + #YELLOW
   CALL FSSTEXT '1. Genesis Device (25,000 cr) - Creates a new planet in an empty sector', 6, 3, , #PROT + #GREEN
   CALL FSSTEXT '2. Planetary Nuke (15,000 cr) - Destroys 40-60% of enemy planet fighters', 7, 3, , #PROT + #RED
   CALL FSSTEXT '3. Warp Boot       (5,000 cr) - Instant emergency escape from ambush', 8, 3, , #PROT + #TURQ
   CALL FSSTEXT 'Item (1-3):', 11, 3, , #PROT + #GREEN
   CALL FSSFIELD 'ZSP', 11, 16, 1, #YELLOW + #USCORE, ''
   CALL FSSTEXT 'Quantity:', 13, 3, , #PROT + #GREEN
   CALL FSSFIELD 'ZSQ', 13, 16, 3, #YELLOW + #USCORE, '1 '
   CALL FSSTEXT '<ENTER> Purchase   <PFK03> Cancel', 22, 3, , #PROT + #PINK
   CALL FSSCURSOR 'ZSP'
   BK = FSSREFRESH()
   SP = STRIP(FSSFGET('ZSP'))
   SQ = STRIP(FSSFGET('ZSQ'))
   CALL FSSCLOSE
   IF BK <> #ENTER | WORDPOS(SP, '1 2 3') = 0 THEN RETURN
   IF \DATATYPE(SQ, 'W') | SQ <= 0 THEN DO
      SHMSG = 'Quantity must be a positive whole number.'
      RETURN
   END
   SELECT
      WHEN SP = '1' THEN DO ; UCOST = 25000 ; UNAME = 'Genesis Device(s)' ; END
      WHEN SP = '2' THEN DO ; UCOST = 15000 ; UNAME = 'Nuke(s)' ; END
      OTHERWISE DO ; UCOST = 5000 ; UNAME = 'Warp Boot(s)' ; END
   END
   COST = UCOST * SQ
   IF COST > STRIP(MONEY) THEN DO
      SHMSG = 'Need ' || COST || ' credits to buy ' || SQ || ' ' || UNAME || '.'
      RETURN
   END
   MONEY = STRIP(MONEY) - COST
   SELECT
      WHEN SP = '1' THEN GENDEV = STRIP(GENDEV) + SQ
      WHEN SP = '2' THEN NUKES  = STRIP(NUKES) + SQ
      OTHERWISE BOOTS = STRIP(BOOTS) + SQ
   END
   CALL UPDATEUSER
   SHMSG = 'Purchased ' || SQ || ' ' || UNAME || ' for ' || COST || ' credits.'
   RETURN

USE_GENESIS:
   IF STRIP(GENDEV) <= 0 THEN DO
      SHMSG = 'You have no Genesis Devices onboard.'
      RETURN
   END
   IF STRIP(KPLANET) <> '' THEN DO
      SHMSG = 'Sector ' || STRIP(SECTID) || ' already has a planet (' || STRIP(PNAME) || ').'
      RETURN
   END
   ADDRESS FSS
   CALL FSSINIT
   CALL FSSTITLE 'LAUNCH GENESIS TORPEDO - SECTOR ' || STRIP(SECTID), #PROT + #YELLOW
   CALL FSSTEXT 'A Genesis Device will form a brand-new planet under your ownership!', 4, 3, , #PROT + #TURQ
   CALL FSSTEXT 'Name your new planet:', 7, 3, , #PROT + #GREEN
   CALL FSSFIELD 'ZGNAME', 7, 26, 30, #YELLOW + #USCORE, 'Genesis ' || STRIP(SECTID)
   CALL FSSTEXT '<ENTER> Launch Genesis Device   <PFK03> Abort', 22, 3, , #PROT + #PINK
   CALL FSSCURSOR 'ZGNAME'
   GK = FSSREFRESH()
   GNAME = STRIP(FSSFGET('ZGNAME'))
   CALL FSSCLOSE
   IF GK <> #ENTER | GNAME = '' THEN RETURN

   PKEY = FIXKEY('PLA' || STRIP(SECTID))
   CALL SPLITRECORD 'PLANET', ''
   PLAKEY = PKEY
   PLANET = RIGHT(STRIP(SECTID), 5, '0')
   PNAME  = GNAME
   PSECT  = STRIP(SECTID)
   PROW   = STRIP(ROW)
   PCOL   = STRIP(COL)
   POWNER = STRIP(USERID)
   PGENDEV = 0
   PFIGHTERS = 500
   PMINES = 0
   PPOSTURE = '3'
   PFOOD  = 50000
   PEQUIP = 50000
   PMATL  = 50000
   PMONEY = 0
   PPROD_F = 1
   PPROD_E = 1
   PPROD_M = 1
   CALL UPDATEPLANET

   KPLANET = PKEY
   CALL WRITESECTOR
   GENDEV = STRIP(GENDEV) - 1
   CALL UPDATEUSER
   CALL ADDNEWS STRIP(HANDLE) || ' created planet ' || GNAME || ' in sector ' || STRIP(SECTID) || '!'
   SHMSG = 'Genesis successful! Planet ' || GNAME || ' created in sector ' || STRIP(SECTID) || '.'
   RETURN

DEPLOY_DEF:
   IF STRIP(SECTID) = 5 THEN DO
      /* Classic Sol / Mr. Kent Easter Egg */
      ADDRESS FSS
      CALL FSSINIT
      CALL FSSTITLE 'SOL ORBITAL DEFENSE INTERCEPT', #PROT + #RED
      CALL FSSTEXT 'As your weapons bay opens above Earth, a red-and-blue blur', 5, 3, , #PROT + #YELLOW
      CALL FSSTEXT 'streaks up from Metropolis at extreme warp velocity!', 6, 3, , #PROT + #YELLOW
      CALL FSSTEXT 'A caped visitor gently welds your torpedo bay shut with heat', 8, 3, , #PROT + #TURQ
      CALL FSSTEXT 'vision and nudges your ship back into peaceful Sol orbit:', 9, 3, , #PROT + #TURQ
      CALL FSSTEXT '"Please keep the hardware out of Sector 5, friend."', 11, 8, , #PROT + #WHITE
      CALL FSSTEXT 'Science Officer identifies the visitor as a Mr. Kent of Earth.', 14, 3, , #PROT + #GREEN
      CALL FSSTEXT 'Press any key to return', 22, 3, , #PROT + #PINK
      CALL FSSREFRESH()
      CALL FSSCLOSE
      SHMSG = 'Mr. Kent politely declined your weapons deployment in Sol.'
      RETURN
   END
   IF IS_SAFEZONE(SECTID) THEN DO
      SHMSG = 'Weapons deployment is prohibited in Federation Safe Zone (Sol)!'
      RETURN
   END
   DKEY = FIXKEY('DEF' || STRIP(SECTID))
   DREC = ''
   ADDRESS TSO
   "VSAMIO OPEN UNISET (READ"
   "VSAMIO READ UNISET (KEY " || DKEY || " VAR DREC"
   RRC = RC
   "VSAMIO CLOSE UNISET"
   ADDRESS FSS
   IF RRC = 0 & LEFT(DREC, 20) = DKEY THEN DO
      CALL SPLITRECORD 'DEFENSE', DREC
      IF STRIP(DOWNER) <> '' & STRIP(DOWNER) <> STRIP(UID) THEN DO
         SHMSG = 'Sector defenses here are controlled by ' || STRIP(DOWNER) || '.'
         RETURN
      END
   END
   ELSE DO
      CALL SPLITRECORD 'DEFENSE', ''
      DEFKEY = DKEY ; DROW = STRIP(ROW) ; DCOL = STRIP(COL)
      DOWNER = STRIP(UID) ; DPOSTURE = '3' ; DFIGHTERS = 0 ; DMINES = 0
   END

   ADDRESS FSS
   CALL FSSINIT
   CALL FSSTITLE 'SECTOR DEFENSE DEPLOYMENT - SECTOR ' || STRIP(SECTID), #PROT
   CALL FSSTEXT 'Currently deployed: Fighters=' || STRIP(DFIGHTERS) || '  Mines=' || STRIP(DMINES), 4, 3, , #PROT + #YELLOW
   CALL FSSTEXT 'On your ship:       Fighters=' || STRIP(FIGHTERS) || '  Mines=' || STRIP(MINES), 5, 3, , #PROT + #WHITE
   CALL FSSTEXT 'Add Fighters (+ to deploy, - to recall):', 8, 3, , #PROT + #GREEN
   CALL FSSFIELD 'ZDF', 8, 46, 9, #YELLOW + #USCORE, '0 '
   CALL FSSTEXT 'Add Mines    (+ to deploy, - to recall):', 10, 3, , #PROT + #GREEN
   CALL FSSFIELD 'ZDM', 10, 46, 9, #YELLOW + #USCORE, '0 '
   CALL FSSTEXT 'Posture (0=Open, 3=Team, 4=Hostile):', 12, 3, , #PROT + #GREEN
   CALL FSSFIELD 'ZDP', 12, 46, 1, #YELLOW + #USCORE, STRIP(DPOSTURE)
   CALL FSSTEXT '<ENTER> Apply   <PFK03> Cancel', 22, 3, , #PROT + #PINK
   CALL FSSCURSOR 'ZDF'
   DK = FSSREFRESH()
   DF = STRIP(FSSFGET('ZDF'))
   DM = STRIP(FSSFGET('ZDM'))
   DP = STRIP(FSSFGET('ZDP'))
   CALL FSSCLOSE
   IF DK <> #ENTER THEN RETURN
   IF DF = '' THEN DF = 0
   IF DM = '' THEN DM = 0
   IF \DATATYPE(DF, 'W') | \DATATYPE(DM, 'W') THEN DO
      SHMSG = 'Fighter and mine deltas must be whole numbers.'
      RETURN
   END
   IF DF > STRIP(FIGHTERS) | (STRIP(DFIGHTERS) + DF) < 0 THEN DO
      SHMSG = 'Invalid fighter deployment amount.'
      RETURN
   END
   IF DM > STRIP(MINES) | (STRIP(DMINES) + DM) < 0 THEN DO
      SHMSG = 'Invalid mine deployment amount.'
      RETURN
   END
   IF WORDPOS(DP, '0 1 2 3 4') > 0 THEN DPOSTURE = DP
   FIGHTERS  = STRIP(FIGHTERS) - DF
   MINES     = STRIP(MINES) - DM
   DFIGHTERS = STRIP(DFIGHTERS) + DF
   DMINES    = STRIP(DMINES) + DM
   DOWNER    = STRIP(UID)
   DEFKEY    = DKEY
   DREC = LEFT(SETRECORD('DEFENSE'), 256)
   ADDRESS TSO
   "VSAMIO OPEN UNISET (UPDATE"
   "VSAMIO READ UNISET (KEY " || DKEY || " UPDATE VAR DUMMY"
   "VSAMIO WRITE UNISET (KEY " || DKEY || " VAR DREC"
   "VSAMIO CLOSE UNISET"
   ADDRESS FSS
   CALL UPDATEUSER
   SHMSG = 'Sector ' || STRIP(SECTID) || ' defenses: ' || DFIGHTERS || ' fighters, ' || DMINES || ' mines.'
   RETURN

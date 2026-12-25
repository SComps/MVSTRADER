/* REXX */
/* Checks sector defenses and other players in current sector */
/* Federation Safe Zone (Sol: sectors 1-10 + surrounds) is hostility-free */
IF IS_SAFEZONE(CURSEC) THEN RETURN
CALL CHECK_SECTOR_DEF
CALL ISHERE
RETURN

CHECK_SECTOR_DEF:
   DKEY = FIXKEY('DEF' || STRIP(CURSEC))
   DREC = ''
   ADDRESS TSO
   "VSAMIO OPEN UNISET (READ"
   IF RC <> 0 THEN RETURN
   "VSAMIO READ UNISET (KEY " || DKEY || " VAR DREC"
   RRC = RC
   "VSAMIO CLOSE UNISET"
   IF RRC <> 0 | LEFT(DREC, 20) <> DKEY THEN RETURN
   CALL SPLITRECORD 'DEFENSE', DREC
   IF STRIP(DOWNER) = '' | STRIP(DOWNER) = STRIP(UID) THEN RETURN
   IF STRIP(DPOSTURE) <> '3' & STRIP(DPOSTURE) <> '4' THEN RETURN
   IF STRIP(DMINES) <= 0 & STRIP(DFIGHTERS) <= 0 THEN RETURN

   CALL MACRO_ABORT
   M_HIT = 0
   M_ARM = 0
   IF STRIP(DMINES) > 0 THEN DO
      M_TRIG = MAX(1, TRUNC(STRIP(DMINES) * (RANDOM(10, 30) / 100)))
      DMG = M_TRIG * RANDOM(18, 22)
      DMINES = MAX(0, STRIP(DMINES) - M_TRIG)
      /* Ship Armor absorbs mine blast first; overflow hits fighters */
      CUR_ARM = STRIP(ARMOR)
      IF \DATATYPE(CUR_ARM, 'W') THEN CUR_ARM = 0
      M_ARM = MIN(CUR_ARM, DMG)
      ARMOR = CUR_ARM - M_ARM
      REM_DMG = DMG - M_ARM
      M_HIT = MIN(STRIP(FIGHTERS), REM_DMG)
      FIGHTERS = MAX(0, STRIP(FIGHTERS) - M_HIT)
      CALL UPDATEUSER
      DREC = LEFT(SETRECORD('DEFENSE'), 256)
      ADDRESS TSO
      "VSAMIO OPEN UNISET (UPDATE"
      "VSAMIO READ UNISET (KEY " || DKEY || " UPDATE VAR DUMMY"
      "VSAMIO WRITE UNISET (KEY " || DKEY || " VAR DREC"
      "VSAMIO CLOSE UNISET"
      ERRMSG = 'Mines (' || STRIP(DOWNER) || ') hit! Armor -' || M_ARM || ', Fighters -' || M_HIT || '!'
   END
   IF STRIP(DFIGHTERS) > 0 & (STRIP(FIGHTERS) > 0 | STRIP(ARMOR) > 0) THEN DO
      ADDRESS FSS
      CALL FSSCLOSE
      CALL FSSINIT
      CALL FSSTITLE 'SECTOR DEFENSE INTERCEPT - SECTOR ' || STRIP(CURSEC), #PROT + #RED
      IF STRIP(DOWNER) = 'CABAL' THEN
         CALL FSSTEXT 'CABAL STRONGHOLD FLEET: ' || STRIP(DFIGHTERS) || ' fighters! (50,000 cr bounty!)', 4, 3, , #PROT + #YELLOW
      ELSE IF STRIP(DOWNER) = 'ROGUE' THEN
         CALL FSSTEXT 'ROGUE MERCENARIES: ' || STRIP(DFIGHTERS) || ' hostile fighters!', 4, 3, , #PROT + #RED
      ELSE
         CALL FSSTEXT 'Defenses owned by ' || STRIP(DOWNER) || ': ' || STRIP(DFIGHTERS) || ' fighters!', 4, 3, , #PROT + #RED
      IF M_ARM > 0 | M_HIT > 0 THEN
         CALL FSSTEXT 'Mines dealt ' || M_ARM || ' armor and ' || M_HIT || ' fighter damage!', 5, 3, , #PROT + #YELLOW
      CALL FSSTEXT 'Your Fighters: ' || STRIP(FIGHTERS) || '  Armor: ' || STRIP(ARMOR) || '  Warp Boots: ' || STRIP(BOOTS), 7, 3, , #PROT + #WHITE
      CALL FSSTEXT '<ENTER> Fight   <PFK04> Warp Boot   <PFK03> Retreat (1 ftr / 5 armor)', 22, 3, , #PROT + #PINK
      SK = FSSREFRESH()
      CALL FSSCLOSE
      IF SK = #PFK04 & STRIP(BOOTS) > 0 THEN DO
         BOOTS = STRIP(BOOTS) - 1
         CURSEC = PICKSECTOR()
         CALL UPDATEUSER
         ERRMSG = 'Warp Boot engaged! Emergency jump to sector ' || CURSEC || '!'
         RETURN
      END
      IF SK = #PFK03 THEN DO
         IF STRIP(FIGHTERS) >= 1 THEN DO
            FIGHTERS = STRIP(FIGHTERS) - 1
            ERRMSG = 'Retreated safely (lost 1 covering fighter).'
         END
         ELSE IF STRIP(ARMOR) >= 5 THEN DO
            ARMOR = STRIP(ARMOR) - 5
            ERRMSG = 'Your ship armor held during retreat (-5 armor).'
         END
         ELSE
            ERRMSG = 'Barely escaped the sector defense grid!'
         CALL UPDATEUSER
         RETURN
      END
      IF SK = #ENTER & STRIP(FIGHTERS) > 0 THEN DO
         W = MIN(STRIP(FIGHTERS), STRIP(DFIGHTERS))
         ML = TRUNC(W * (RANDOM(30, 60) / 100))
         DL = TRUNC(W * (RANDOM(40, 75) / 100))
         FIGHTERS  = MAX(0, STRIP(FIGHTERS) - ML)
         DFIGHTERS = MAX(0, STRIP(DFIGHTERS) - DL)
         DEF_OWN = STRIP(DOWNER)
         IF DFIGHTERS = 0 & DEF_OWN = 'CABAL' THEN DO
            MONEY = STRIP(MONEY) + 50000
            CALL ADDNEWS STRIP(HANDLE) || ' smashed the Cabal Stronghold in sector ' || STRIP(CURSEC) || '!'
            CALL SEND_MAIL STRIP(UID), 'Imperial Commendation! +50,000 cr bounty for defeating the Cabal Fleet!'
            ERRMSG = 'COWABUNGA! Cabal Stronghold defeated! +50,000 cr Imperial Commendation!'
         END
         ELSE DO
            IF DEF_OWN <> 'CABAL' & DEF_OWN <> 'ROGUE' & DL > 0 THEN
               CALL SEND_MAIL DEF_OWN, STRIP(HANDLE) || ' destroyed ' || DL || ' of your fighters in sec ' || STRIP(CURSEC) || '.'
            ERRMSG = 'Defense skirmish: destroyed ' || DL || ' enemy, lost ' || ML || ' fighters.'
         END
         CALL UPDATEUSER
         DREC = LEFT(SETRECORD('DEFENSE'), 256)
         ADDRESS TSO
         "VSAMIO OPEN UNISET (UPDATE"
         "VSAMIO READ UNISET (KEY " || DKEY || " UPDATE VAR DUMMY"
         "VSAMIO WRITE UNISET (KEY " || DKEY || " VAR DREC"
         "VSAMIO CLOSE UNISET"
      END
   END
   ADDRESS FSS
   RETURN

ISHERE:
   THIS_SECTOR = STRIP(CURSEC)
   DROP ENEMIES.
   ENEMIES.0 = 0

   /* Scan PLY* records in a single READ-only pass, then close before any update */
   ADDRESS TSO
   "VSAMIO OPEN UNISET (READ"
   IF RC <> 0 THEN RETURN
   "VSAMIO LOCATE UNISET (KEY PLY"
   IF RC = 0 THEN DO FOREVER
      THISPLY = ''
      "VSAMIO READ UNISET (NEXT VAR THISPLY"
      IF RC <> 0 THEN LEAVE
      IF LEFT(THISPLY, 3) <> 'PLY' THEN LEAVE
      CALL SPLITRECORD 'PLWORK', THISPLY
      IF STRIP(WPLRKEY) = STRIP(PLRKEY) THEN ITERATE
      /* Do not intercept same-team allies */
      IF STRIP(TEAM) <> '0' & STRIP(TEAM) <> '' & STRIP(WTEAM) = STRIP(TEAM) THEN ITERATE
      IF STRIP(WCURSEC) = THIS_SECTOR & STRIP(WFIGHTERS) > 0 THEN DO
         EC = ENEMIES.0 + 1
         ENEMIES.EC = THISPLY
         ENEMIES.0 = EC
      END
   END
   "VSAMIO CLOSE UNISET"

   /* Run encounters after UNISET is closed so updates do not collide */
   DO EI = 1 TO ENEMIES.0
      CALL SPLITRECORD 'PLWORK', ENEMIES.EI
      IF STRIP(FIGHTERS) <= 0 THEN LEAVE
      CALL BATTLESCREEN
   END
   ADDRESS FSS
   RETURN

COMPSCORE:
   MYCARGO = (STRIP(FOOD) + STRIP(EQUIP) + STRIP(MATL)) * STRIP(HOLDS)
   MYDEFENSE = STRIP(FIGHTERS) * 2
   MYSCORE = MYCARGO + MYDEFENSE + STRIP(MONEY)

   THEIRCARGO = (STRIP(WFOOD) + STRIP(WEQUIP) + STRIP(WMATL)) * STRIP(WHOLDS)
   THEIRDEFENSE = STRIP(WFIGHTERS) * 2
   THEIRSCORE = THEIRCARGO + THEIRDEFENSE + STRIP(WMONEY)

   IF MYSCORE <= 0 & THEIRSCORE <= 0 THEN
      ODDS = 0.5
   ELSE IF MYSCORE >= THEIRSCORE THEN
      ODDS = THEIRSCORE / MAX(MYSCORE, 1)
   ELSE
      ODDS = MYSCORE / MAX(THEIRSCORE, 1)
   PCT = FORMAT(ODDS * 100, , 0)
   RETURN

BATTLE:
   ARG SENDF, STANCE
   /* Simulate combat in up to 50 rounds so large fleets resolve quickly */
   MY_IN = MIN(SENDF, STRIP(FIGHTERS))
   EN_IN = STRIP(WFIGHTERS)
   ROUNDS = MIN(MIN(MY_IN, EN_IN), 50)
   IF ROUNDS <= 0 THEN DO
      WELOSE = 0
      THEYLOSE = 0
      RETURN
   END
   SCALE = MAX(TRUNC(MIN(MY_IN, EN_IN) / ROUNDS), 1)
   WELOSE = 0
   THEYLOSE = 0

   /* Aggressive deals more damage both ways; Defensive reduces losses */
   IF STANCE = 'D' THEN
      HITMAX = 320
   ELSE
      HITMAX = 240

   LOW = PCT
   HIGH = 200 - PCT
   DO BI = 1 TO ROUNDS
      BRAND = RANDOM(1, HITMAX)
      IF BRAND > 200 THEN ITERATE
      IF BRAND >= LOW & BRAND <= HIGH THEN
         WELOSE = WELOSE + SCALE
      ELSE
         THEYLOSE = THEYLOSE + SCALE
   END
   IF WELOSE > MY_IN THEN WELOSE = MY_IN
   IF THEYLOSE > EN_IN THEN THEYLOSE = EN_IN
   RETURN

BATTLESCREEN:
   CALL MACRO_ABORT
   ADDRESS FSS
   CALL FSSCLOSE
   CALL FSSINIT
   ENEMY = STRIP(WHANDLE)
   CALL COMPSCORE
   CALL FSSTITLE 'BATTLE CONTROL SYSTEM (ODDS ' || PCT || '%)', #PROT + #RED
   CALL FSSTEXT ENEMY || ' is in this sector with ' || STRIP(WFIGHTERS) || ' fighters!', 4, 2, , #PROT + #RED
   CALL FSSTEXT ENEMY || ' moves to intercept!', 5, 2, , #PROT + #RED + #BLINK
   CALL FSSTEXT 'Your fighters: ' || STRIP(FIGHTERS), 6, 2, , #PROT + #YELLOW
   CALL FSSTEXT 'Response:', 8, 2, , #PROT + #GREEN
   CALL FSSTEXT 'Fighters:', 9, 2, , #PROT + #GREEN
   CALL FSSTEXT '<A>ggressive, <D>efensive', 8, 35, , #PROT + #WHITE
   CALL FSSTEXT 'Fighters to commit to battle', 9, 35, , #PROT + #WHITE
   CALL FSSTEXT '<ENTER> Engage   <PFK04> Warp Boot (' || STRIP(BOOTS) || ')   <PFK03> RETREAT!', 23, 2, , #PROT + #WHITE
   CALL FSSFIELD 'ZRESPONSE', 8, 13, 1, #YELLOW + #USCORE, 'A'
   CALL FSSFIELD 'ZFIGHTER', 9, 13, 10, #YELLOW + #USCORE, STRIP(FIGHTERS) || ' '
   CALL FSSCURSOR 'ZRESPONSE'

   /* Prompt player BEFORE running combat */
   DO FOREVER
      PKEY = FSSREFRESH()
      IF PKEY = #PFK03 THEN DO
         ERRMSG = 'You retreated from ' || ENEMY || '.'
         CALL FSSCLOSE
         RETURN
      END
      IF PKEY = #PFK04 THEN DO
         IF STRIP(BOOTS) > 0 THEN DO
            BOOTS = STRIP(BOOTS) - 1
            CURSEC = PICKSECTOR()
            CALL UPDATEUSER
            ERRMSG = 'Warp Boot fired! Escaped ' || ENEMY || ' to sector ' || CURSEC || '!'
            CALL FSSCLOSE
            RETURN
         END
         CALL FSSZERRSM 'NO WARP BOOTS'
         ITERATE
      END
      STANCE = STRIP(TRANSLATE(FSSFGET('ZRESPONSE')))
      SENDF = STRIP(FSSFGET('ZFIGHTER'))
      IF STANCE <> 'A' & STANCE <> 'D' THEN DO
         CALL FSSZERRSM 'ENTER A OR D'
         CALL FSSCURSOR 'ZRESPONSE'
         ITERATE
      END
      IF \DATATYPE(SENDF, 'W') | SENDF < 1 | SENDF > STRIP(FIGHTERS) THEN DO
         CALL FSSZERRSM 'INVALID FIGHTER COUNT'
         CALL FSSCURSOR 'ZFIGHTER'
         ITERATE
      END
      IF PKEY = #ENTER THEN LEAVE
   END
   CALL FSSCLOSE

   CALL BATTLE SENDF, STANCE
   /* Enemy armor absorbs initial hits before enemy fighters fall */
   EN_ARM = STRIP(WARMOR)
   IF \DATATYPE(EN_ARM, 'W') THEN EN_ARM = 0
   ARM_HIT = MIN(EN_ARM, THEYLOSE)
   WARMOR = EN_ARM - ARM_HIT
   FGT_HIT = THEYLOSE - ARM_HIT

   FIGHTERS = MAX(0, STRIP(FIGHTERS) - WELOSE)
   WFIGHTERS = MAX(0, STRIP(WFIGHTERS) - FGT_HIT)

   /* 25% Combat Salvage & Rogue Mercenaries if enemy ship defeated */
   SALV_MSG = ''
   IF WFIGHTERS = 0 THEN DO
      CALL SHIP_STATS STRIP(SHIP)
      SALV_H = MIN(MAX(0, SH_MAXH - STRIP(HOLDS)), MAX(0, TRUNC(STRIP(WHOLDS) / 4)))
      SALV_F = TRUNC(STRIP(WFOOD) / 4)
      SALV_E = TRUNC(STRIP(WEQUIP) / 4)
      SALV_M = TRUNC(STRIP(WMATL) / 4)
      HOLDS = STRIP(HOLDS) + SALV_H
      FREE_S = MAX(0, STRIP(HOLDS) - (STRIP(FOOD) + STRIP(EQUIP) + STRIP(MATL)))
      SF = MIN(FREE_S, SALV_F) ; FREE_S = FREE_S - SF
      SE = MIN(FREE_S, SALV_E) ; FREE_S = FREE_S - SE
      SM = MIN(FREE_S, SALV_M)
      FOOD  = STRIP(FOOD) + SF ; WFOOD  = MAX(0, STRIP(WFOOD) - SF)
      EQUIP = STRIP(EQUIP) + SE ; WEQUIP = MAX(0, STRIP(WEQUIP) - SE)
      MATL  = STRIP(MATL) + SM ; WMATL  = MAX(0, STRIP(WMATL) - SM)
      IF SALV_H > 0 | SF + SE + SM > 0 THEN
         SALV_MSG = 'Salvaged +' || SALV_H || ' holds (F:' || SF || ' E:' || SE || ' M:' || SM || ')!'
      /* Convert defeated player's sector defenses into Rogue Mercenaries */
      IF LEFT(STRIP(WPLRKEY), 7) <> 'PLY_NPC' THEN
         CALL MAKE_ROGUES STRIP(WUSERID)
   END

   /* Persist both players' updated state & notify victim by subspace mail */
   CALL UPDATEUSER
   CALL UPDATEENEMY
   IF LEFT(STRIP(WPLRKEY), 7) <> 'PLY_NPC' THEN
      CALL SEND_MAIL STRIP(WUSERID), STRIP(HANDLE) || ' hit you in sec ' || STRIP(CURSEC) || ' (-' || ARM_HIT || ' arm, -' || FGT_HIT || ' ftr).'
   IF WFIGHTERS = 0 | FGT_HIT >= 500 THEN
      CALL ADDNEWS STRIP(HANDLE) || ' battled ' || ENEMY || ' in sector ' || STRIP(CURSEC) || '!'

   /* Show battle outcome */
   ADDRESS FSS
   CALL FSSINIT
   CALL FSSTITLE 'BATTLE REPORT', #PROT + #YELLOW
   CALL FSSTEXT 'The battle raged across the sector...', 4, 2, , #PROT + #PINK
   CALL FSSTEXT 'You destroyed ' || FGT_HIT || ' fighters and ' || ARM_HIT || ' armor on ' || ENEMY || '.', 6, 2, , #PROT + #GREEN
   CALL FSSTEXT ENEMY || ' destroyed ' || WELOSE || ' of your fighters.', 7, 2, , #PROT + #RED
   CALL FSSTEXT 'Your remaining fighters:  ' || FIGHTERS, 9, 2, , #PROT + #YELLOW
   CALL FSSTEXT ENEMY || '''s remaining fighters: ' || WFIGHTERS, 10, 2, , #PROT + #YELLOW
   IF SALV_MSG <> '' THEN
      CALL FSSTEXT SALV_MSG, 12, 2, , #PROT + #TURQ
   IF FIGHTERS > 0 THEN DO
      IF WFIGHTERS = 0 THEN
         RESLT = 'Glorious victory! Enemy forces have been eliminated.'
      ELSE IF FGT_HIT > WELOSE THEN
         RESLT = 'You gained the upper hand, though the fight is not over.'
      ELSE
         RESLT = 'Your forces took heavy losses, but held the line.'
   END
   ELSE
      RESLT = 'Your fighters were wiped out! You barely escaped.'
   CALL FSSTEXT RESLT, 14, 2, , #PROT + #WHITE
   CALL FSSTEXT 'PRESS ENTER TO CONTINUE', 23, 2, , #PROT + #WHITE
   CALL FSSREFRESH()
   CALL FSSCLOSE
   RETURN

MAKE_ROGUES:
   /* Convert all sector defenses owned by a defeated player to ROGUE */
   ARG DEAD_UID
   DROP RKEYS.
   RKEYS.0 = 0
   ADDRESS TSO
   "VSAMIO OPEN UNISET (READ"
   IF RC = 0 THEN DO
      "VSAMIO LOCATE UNISET (KEY DEF"
      IF RC = 0 THEN DO FOREVER
         DREC = ''
         "VSAMIO READ UNISET (NEXT VAR DREC"
         IF RC <> 0 | LEFT(DREC, 3) <> 'DEF' THEN LEAVE
         CALL SPLITRECORD 'DEFENSE', DREC
         IF STRIP(DOWNER) = DEAD_UID THEN DO
            RC_I = RKEYS.0 + 1
            RKEYS.RC_I = LEFT(DREC, 20)
            RKEYS.0 = RC_I
         END
      END
      "VSAMIO CLOSE UNISET"
   END
   IF RKEYS.0 > 0 THEN DO
      "VSAMIO OPEN UNISET (UPDATE"
      IF RC = 0 THEN DO
         DO RI = 1 TO RKEYS.0
            DREC = ''
            "VSAMIO READ UNISET (KEY " || RKEYS.RI || " UPDATE VAR DREC"
            IF RC = 0 THEN DO
               CALL SPLITRECORD 'DEFENSE', DREC
               DOWNER = 'ROGUE'
               DPOSTURE = '4'
               DREC = LEFT(SETRECORD('DEFENSE'), 256)
               "VSAMIO WRITE UNISET (KEY " || RKEYS.RI || " VAR DREC"
            END
         END
         "VSAMIO CLOSE UNISET"
      END
   END
   ADDRESS FSS
   RETURN

UPDATEENEMY:
   ENKEY = STRIP(WPLRKEY)
   ENREC = LEFT(SETRECORD('PLWORK'), 256)
   ADDRESS TSO
   "VSAMIO OPEN UNISET (UPDATE"
   "VSAMIO READ UNISET (KEY " || ENKEY || " UPDATE VAR DUMMYREC"
   "VSAMIO WRITE UNISET (KEY " || ENKEY || " VAR ENREC"
   "VSAMIO CLOSE UNISET"
   ADDRESS FSS
   RETURN

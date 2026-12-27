/* REXX */
/* ================================================================ */
/* TRCOMBAT - MULTI-ROUND TACTICAL COMBAT: DEFENSES, NPCS & PVP     */
/* Cycles round-by-round until settled: Attack, Defend, Bribe,      */
/* Warp Boot, or Retreat — accepting Fighter/Credit amounts.        */
/* ================================================================ */
ARG UID, CURSEC
UID = STRIP(UID) ; CURSEC = STRIP(CURSEC)

/* Federation Safe Zone is hostility-free */
SR = TRUNC((CURSEC - 1) / 350) + 1 ; SC = ((CURSEC - 1) // 350) + 1
IF SR <= 2 & SC <= 11 THEN RETURN 0

CALL LOAD_ME
CALL CHECK_DEFENSES
IF CURSEC_CHANGED = 1 THEN RETURN 0
CALL CHECK_SHIPS
RETURN 0

LOAD_ME:
  CURSEC_CHANGED = 0
  SQL = "SELECT HANDLE,TEAM_ID,SHIP_CLASS,HOLDS,FOOD,EQUIP,MATL," ,
    "MONEY,FIGHTERS,ARMOR,BOOTS FROM TRADER.PLAYERS WHERE USERID='"UID"'"
  ADDRESS DSNREXX "EXECSQL PREPARE S1 FROM :SQL"
  ADDRESS DSNREXX "EXECSQL DECLARE C1 CURSOR FOR S1"
  ADDRESS DSNREXX "EXECSQL OPEN C1"
  ADDRESS DSNREXX "EXECSQL FETCH C1 INTO :HANDLE,:TEAM,:SHIP,:HOLDS," ,
    ":FOOD,:EQUIP,:MATL,:MONEY,:FIGHTERS,:ARMOR,:BOOTS"
  ADDRESS DSNREXX "EXECSQL CLOSE C1"
  HANDLE = STRIP(HANDLE)
  RETURN

SAVE_ME:
  SQL = "UPDATE TRADER.PLAYERS SET HOLDS="HOLDS",FOOD="FOOD"," ,
    "EQUIP="EQUIP",MATL="MATL",MONEY="MONEY",FIGHTERS="FIGHTERS"," ,
    "ARMOR="ARMOR",BOOTS="BOOTS",CUR_SEC="CURSEC" WHERE USERID='"UID"'"
  ADDRESS DSNREXX "EXECSQL EXECUTE IMMEDIATE :SQL"
  ADDRESS DSNREXX "EXECSQL COMMIT"
  RETURN

ADD_LOG:
  PARSE ARG LTXT
  BR1 = BR2 ; BR2 = BR3 ; BR3 = BR4 ; BR4 = LEFT(LTXT, 74)
  RETURN

/* ================================================================ */
/* 1. SECTOR DEFENSE INTERCEPT (CABAL / ROGUE / PLAYER DEFENSES)    */
/* ================================================================ */
CHECK_DEFENSES:
  SQL = "SELECT OWNER_UID,POSTURE,FIGHTERS,MINES FROM TRADER.DEFENSES" ,
    "WHERE SECT_ID="CURSEC
  ADDRESS DSNREXX "EXECSQL PREPARE S1 FROM :SQL"
  ADDRESS DSNREXX "EXECSQL DECLARE C1 CURSOR FOR S1"
  ADDRESS DSNREXX "EXECSQL OPEN C1"
  ADDRESS DSNREXX "EXECSQL FETCH C1 INTO :DOWN,:DPOST,:DFGT,:DMIN"
  FRC = SQLCODE
  ADDRESS DSNREXX "EXECSQL CLOSE C1"
  IF FRC <> 0 THEN RETURN
  DOWN = STRIP(DOWN)
  IF DOWN = '' | DOWN = UID THEN RETURN
  IF DPOST <> '3' & DPOST <> '4' THEN RETURN
  IF DFGT <= 0 & DMIN <= 0 THEN RETURN

  /* Armor-first Mine damage on entry */
  M_ARM = 0 ; M_FGT = 0
  IF DMIN > 0 THEN DO
    MT = MAX(1, TRUNC(DMIN * RANDOM(10, 30) / 100))
    DMG = MT * RANDOM(18, 22)
    DMIN = MAX(0, DMIN - MT)
    M_ARM = MIN(ARMOR, DMG) ; ARMOR = ARMOR - M_ARM
    M_FGT = MIN(FIGHTERS, DMG - M_ARM) ; FIGHTERS = FIGHTERS - M_FGT
    CALL SAVE_ME
    SQL = "UPDATE TRADER.DEFENSES SET MINES="DMIN" WHERE SECT_ID="CURSEC
    ADDRESS DSNREXX "EXECSQL EXECUTE IMMEDIATE :SQL"
    ADDRESS DSNREXX "EXECSQL COMMIT"
  END
  IF DFGT <= 0 THEN RETURN

  BTITLE = 'SECTOR DEFENSE INTERCEPT'
  BR1 = '' ; BR2 = '' ; BR3 = '' ; BR4 = '' ; ZMSG = ''
  IF M_ARM + M_FGT > 0 THEN
    CALL ADD_LOG 'Mines detonated! Armor -'M_ARM', Fighters -'M_FGT'!'
  RD = 1 ; TOT_DL = 0 ; INIT_DF = DFGT

  DO FOREVER
    IF DOWN = 'CABAL' THEN
      BL1 = 'CABAL STRONGHOLD FLEET in Sector' CURSEC '(50,000 cr bounty!)'
    ELSE IF DOWN = 'ROGUE' THEN
      BL1 = 'ROGUE MERCENARY PATROL in Sector' CURSEC '(Bribeable!)'
    ELSE BL1 = 'Sector Defenses owned by' DOWN 'in Sector' CURSEC
    BL2 = 'A=Attack  D=Defend  B=Bribe (ROGUE)  W=Warp Boot  R=Retreat'
    BL3 = 'Enter Fighters (A/D) or Credits (B) in Amount, or leave blank.'
    SFIGHT = FIGHTERS ; SARMOR = ARMOR ; SMONEY = MONEY ; SBOOTS = BOOTS
    EFIGHT = DFGT ; EARMOR = DMIN
    ZACT = 'A' ; ZFIG = ''
    ADDRESS DSNREXX "EXECSQL COMMIT"
    ADDRESS ISPEXEC "DISPLAY PANEL(TRBTL)"
    DRC = RC
    ZACT = STRIP(TRANSLATE(ZACT)) ; ZFIG = STRIP(ZFIG)

    IF DRC >= 8 | MYPF = 'PF03' | ZACT = 'R' THEN DO
      IF FIGHTERS >= 1 THEN DO
        FIGHTERS = FIGHTERS - 1 ; ZMSG = 'Retreated from defenses (-1 ftr).'
      END
      ELSE IF ARMOR >= 5 THEN DO
        ARMOR = ARMOR - 5 ; ZMSG = 'Retreated under fire (-5 armor).'
      END
      ELSE ZMSG = 'Barely escaped the defense grid!'
      CALL SAVE_DEF_END
      RETURN
    END

    IF ZACT = 'W' THEN DO
      IF BOOTS <= 0 THEN DO
        ZMSG = 'No Warp Boots onboard!' ; ITERATE
      END
      BOOTS = BOOTS - 1
      CURSEC = ((RANDOM(1, 350) - 1) * 350) + RANDOM(1, 350)
      CURSEC_CHANGED = 1
      ZMSG = 'Warp Boot fired! Jumped to Sector' CURSEC'!'
      CALL SAVE_DEF_END
      RETURN
    END

    IF ZACT = 'B' THEN DO
      IF DOWN <> 'ROGUE' THEN DO
        ZMSG = DOWN 'defenses cannot be bribed!'
        CALL ADD_LOG 'Rd' RD':' DOWN 'refuses all bribes!'
        RD = RD + 1 ; ITERATE
      END
      ASK = MAX(500, DFGT * 8)
      IF ZFIG = '' THEN DO
        ZMSG = 'Rogues demand' ASK 'credits to stand down (enter in Amount).'
        ITERATE
      END
      IF \DATATYPE(ZFIG,'W') | ZFIG <= 0 | ZFIG > MONEY THEN DO
        ZMSG = 'Enter a bribe between 1 and' MONEY 'credits.' ; ITERATE
      END
      B_OK = (ZFIG >= ASK)
      IF \B_OK & ZFIG >= TRUNC(ASK * 75 / 100) & RANDOM(1,2) = 1 THEN B_OK = 1
      IF B_OK THEN DO
        MONEY = MONEY - ZFIG
        ZMSG = 'Bribe of' ZFIG 'cr accepted! Rogue Mercenaries let you pass.'
        CALL SAVE_DEF_END
        RETURN
      END
      /* Lowball bribe rejected — enemy takes a parting shot */
      HIT = MIN(FIGHTERS, MAX(1, TRUNC(DFGT * RANDOM(5, 12) / 100)))
      FIGHTERS = FIGHTERS - HIT
      CALL ADD_LOG 'Rd' RD': Bribe' ZFIG 'cr rejected! -'HIT ,
        'ftrs (ask ~'ASK').'
      ZMSG = 'Bribe rejected! Rogues want ~'ASK 'cr.'
      RD = RD + 1
      IF FIGHTERS <= 0 THEN DO
        CALL HANDLE_DEFEAT 'Rogue Mercenaries' ; CALL SAVE_DEF_END ; RETURN
      END
      ITERATE
    END

    IF ZACT <> 'A' & ZACT <> 'D' THEN DO
      ZMSG = 'Choose A (Attack), D (Defend), B (Bribe), W (Boot), or R.'
      ITERATE
    END

    IF ZFIG = '' THEN DO
      IF ZACT = 'D' THEN SENDF = MIN(FIGHTERS, MAX(1, TRUNC(FIGHTERS / 2)))
      ELSE SENDF = FIGHTERS
    END
    ELSE IF \DATATYPE(ZFIG,'W') | ZFIG < 1 | ZFIG > FIGHTERS THEN DO
      ZMSG = 'Commit 1 to' FIGHTERS 'fighters (or leave blank).' ; ITERATE
    END
    ELSE SENDF = ZFIG

    W = MIN(SENDF, DFGT)
    IF ZACT = 'D' THEN DO
      ML = TRUNC(W * RANDOM(15, 35) / 100)
      DL = MAX(1, TRUNC(W * RANDOM(25, 50) / 100))
      LBL = 'Defend'
    END
    ELSE DO
      ML = TRUNC(W * RANDOM(30, 60) / 100)
      DL = MAX(1, TRUNC(W * RANDOM(45, 80) / 100))
      LBL = 'Attack'
    END
    ML = MIN(FIGHTERS, ML) ; DL = MIN(DFGT, DL)
    FIGHTERS = FIGHTERS - ML ; DFGT = DFGT - DL ; TOT_DL = TOT_DL + DL
    CALL ADD_LOG 'Rd' RD '('LBL' 'SENDF'): foe -'DL ,
      '('DFGT' left), you -'ML'.'
    ZMSG = '' ; RD = RD + 1

    IF DFGT = 0 THEN DO
      IF DOWN = 'CABAL' THEN DO
        MONEY = MONEY + 50000
        SQL = "INSERT INTO TRADER.NEWS (NEWS_TEXT) VALUES ('"HANDLE ,
          "smashed the Cabal Stronghold in sec" CURSEC"!')"
        ADDRESS DSNREXX "EXECSQL EXECUTE IMMEDIATE :SQL"
        SQL = "INSERT INTO TRADER.MAILBOX (TO_UID,MSG_TEXT) VALUES ('"UID"'," ,
          "'Imperial Commendation! +50,000 cr bounty for defeating the Cabal!')"
        ADDRESS DSNREXX "EXECSQL EXECUTE IMMEDIATE :SQL"
        ZMSG = 'VICTORY! Cabal Stronghold cleared! +50,000 cr bounty!'
      END
      ELSE DO
        BNT = MAX(1000, MIN(15000, INIT_DF * 3))
        IF DOWN = 'ROGUE' THEN DO
          MONEY = MONEY + BNT
          ZMSG = 'VICTORY! Rogue Mercenaries cleared! +'BNT' cr bounty!'
        END
        ELSE ZMSG = 'VICTORY! Cleared' DOWN 'defenses in Sector' CURSEC'!'
      END
      CALL SAVE_DEF_END
      RETURN
    END

    IF FIGHTERS <= 0 THEN DO
      CALL HANDLE_DEFEAT DOWN 'defenses'
      CALL SAVE_DEF_END
      RETURN
    END
  END

SAVE_DEF_END:
  IF DOWN <> 'CABAL' & DOWN <> 'ROGUE' & TOT_DL > 0 THEN DO
    SQL = "INSERT INTO TRADER.MAILBOX (TO_UID,MSG_TEXT) VALUES ('"DOWN"'," ,
      "'"HANDLE" destroyed "TOT_DL" of your fighters in sec "CURSEC".')"
    ADDRESS DSNREXX "EXECSQL EXECUTE IMMEDIATE :SQL"
  END
  SQL = "UPDATE TRADER.DEFENSES SET FIGHTERS="DFGT" WHERE SECT_ID="CURSEC
  ADDRESS DSNREXX "EXECSQL EXECUTE IMMEDIATE :SQL"
  CALL SAVE_ME
  ADDRESS ISPEXEC "VPUT (ZMSG) SHARED"
  RETURN

/* ================================================================ */
/* 2. HOSTILE SHIP INTERCEPT (NPCS / PIRATES / MERCENARIES / PVP)   */
/* ================================================================ */
CHECK_SHIPS:
  SQL = "SELECT USERID,IS_NPC,HANDLE,TEAM_ID,HOLDS,FOOD,EQUIP,MATL," ,
    "FIGHTERS,ARMOR FROM TRADER.PLAYERS" ,
    "WHERE CUR_SEC="CURSEC" AND USERID<>'"UID"' AND FIGHTERS>0"
  ADDRESS DSNREXX "EXECSQL PREPARE S1 FROM :SQL"
  ADDRESS DSNREXX "EXECSQL DECLARE C1 CURSOR FOR S1"
  ADDRESS DSNREXX "EXECSQL OPEN C1"
  EN.0 = 0
  DO FOREVER
    ADDRESS DSNREXX "EXECSQL FETCH C1 INTO :EU,:ENPC,:EH,:ETM,:EHL," ,
      ":EFD,:EEQ,:EMT,:EFG,:EAR"
    IF RC <> 0 | SQLCODE <> 0 THEN LEAVE
    IF TEAM > 0 & ETM = TEAM THEN ITERATE
    N = EN.0 + 1
    EN.N = STRIP(EU)'|'ENPC'|'STRIP(EH)'|'EHL'|'EFD'|'EEQ'|'EMT'|'EFG'|'EAR
    EN.0 = N
  END
  ADDRESS DSNREXX "EXECSQL CLOSE C1"

  DO I = 1 TO EN.0
    IF FIGHTERS <= 0 | CURSEC_CHANGED = 1 THEN LEAVE
    PARSE VAR EN.I EU '|' ENPC '|' EH '|' EHL '|' EFD '|' EEQ ,
      '|' EMT '|' EFG '|' EAR
    BTITLE = 'HOSTILE SHIP INTERCEPT'
    BR1 = '' ; BR2 = '' ; BR3 = '' ; BR4 = '' ; ZMSG = ''
    RD = 1 ; INIT_EFG = EFG ; TOT_AH = 0 ; TOT_FH = 0

    DO FOREVER
      BL1 = EH 'intercepts you in Sector' CURSEC'!'
      IF ENPC = 'Y' THEN
        BL2 = 'A=Attack  D=Defend  B=Bribe  W=Warp Boot  R=Retreat'
      ELSE
        BL2 = 'PvP Combat! A=Attack  D=Defend  W=Warp Boot  R=Retreat'
      BL3 = 'Enter Fighters (A/D) or Credits (B) in Amount, or leave blank.'
      SFIGHT = FIGHTERS ; SARMOR = ARMOR ; SMONEY = MONEY ; SBOOTS = BOOTS
      EFIGHT = EFG ; EARMOR = EAR
      ZACT = 'A' ; ZFIG = ''
      ADDRESS DSNREXX "EXECSQL COMMIT"
      ADDRESS ISPEXEC "DISPLAY PANEL(TRBTL)"
      DRC = RC
      ZACT = STRIP(TRANSLATE(ZACT)) ; ZFIG = STRIP(ZFIG)

      IF DRC >= 8 | MYPF = 'PF03' | ZACT = 'R' THEN DO
        IF FIGHTERS >= 1 THEN DO
          FIGHTERS = FIGHTERS - 1 ; ZMSG = 'Disengaged from' EH '(-1 ftr).'
        END
        ELSE ZMSG = 'Disengaged from' EH'.'
        CALL SAVE_SHIP_END
        LEAVE
      END

      IF ZACT = 'W' THEN DO
        IF BOOTS <= 0 THEN DO ; ZMSG = 'No Warp Boots onboard!' ; ITERATE ; END
        BOOTS = BOOTS - 1
        CURSEC = ((RANDOM(1, 350) - 1) * 350) + RANDOM(1, 350)
        CURSEC_CHANGED = 1
        ZMSG = 'Warp Boot fired! Escaped' EH 'to Sector' CURSEC'!'
        CALL SAVE_SHIP_END
        LEAVE
      END

      IF ZACT = 'B' THEN DO
        IF ENPC <> 'Y' THEN DO
          ZMSG = 'Human pilots cannot be bribed!' ; ITERATE
        END
        ASK = MAX(1000, EFG * 6)
        IF ZFIG = '' THEN DO
          ZMSG = EH 'demands' ASK 'credits to let you go (enter in Amount).'
          ITERATE
        END
        IF \DATATYPE(ZFIG,'W') | ZFIG <= 0 | ZFIG > MONEY THEN DO
          ZMSG = 'Enter a bribe between 1 and' MONEY 'credits.' ; ITERATE
        END
        B_OK = (ZFIG >= ASK)
      IF \B_OK & ZFIG >= TRUNC(ASK * 75 / 100) & RANDOM(1,2) = 1 THEN B_OK = 1
      IF B_OK THEN DO
          MONEY = MONEY - ZFIG
          ZMSG = EH 'accepted your' ZFIG 'cr bribe and broke off!'
          CALL SAVE_SHIP_END
          LEAVE
        END
        HIT = MIN(FIGHTERS, MAX(1, TRUNC(EFG * RANDOM(5, 12) / 100)))
        FIGHTERS = FIGHTERS - HIT
        CALL ADD_LOG 'Rd' RD': Bribe' ZFIG 'cr rejected! -'HIT ,
        'ftrs (ask ~'ASK').'
        ZMSG = EH 'scoffs at your offer! Wants ~'ASK 'cr.'
        RD = RD + 1
        IF FIGHTERS <= 0 THEN DO
          CALL HANDLE_DEFEAT EH ; CALL SAVE_SHIP_END ; LEAVE
        END
        ITERATE
      END

      IF ZACT <> 'A' & ZACT <> 'D' THEN DO
        ZMSG = 'Choose A (Attack), D (Defend), B (Bribe), W (Boot), or R.'
        ITERATE
      END

      IF ZFIG = '' THEN DO
        IF ZACT = 'D' THEN SENDF = MIN(FIGHTERS, MAX(1, TRUNC(FIGHTERS / 2)))
        ELSE SENDF = FIGHTERS
      END
      ELSE IF \DATATYPE(ZFIG,'W') | ZFIG < 1 | ZFIG > FIGHTERS THEN DO
        ZMSG = 'Commit 1 to' FIGHTERS 'fighters (or leave blank).' ; ITERATE
      END
      ELSE SENDF = ZFIG

      W = MIN(SENDF, EFG + EAR)
      IF ZACT = 'D' THEN DO
        ML = TRUNC(W * RANDOM(15, 35) / 100)
        TL = MAX(1, TRUNC(W * RANDOM(25, 50) / 100))
        LBL = 'Defend'
      END
      ELSE DO
        ML = TRUNC(W * RANDOM(30, 60) / 100)
        TL = MAX(1, TRUNC(W * RANDOM(45, 80) / 100))
        LBL = 'Attack'
      END
      AHIT = MIN(EAR, TL) ; EAR = EAR - AHIT ; TOT_AH = TOT_AH + AHIT
      FHIT = MIN(EFG, TL - AHIT) ; EFG = EFG - FHIT ; TOT_FH = TOT_FH + FHIT
      ML = MIN(FIGHTERS, ML) ; FIGHTERS = FIGHTERS - ML
      CALL ADD_LOG 'Rd' RD '('LBL' 'SENDF'): 'EH ,
        '-'AHIT'a/-'FHIT'f, you -'ML'f.'
      ZMSG = '' ; RD = RD + 1

      IF EFG = 0 THEN DO
        /* 25% Salvage + NPC Bounty / Rogue Mercenaries on defeat */
        SALV = ''
        MAXH.0=250 ; MAXH.1=300 ; MAXH.2=1500 ; MAXH.3=600 ; MAXH.4=1000
        SH = MIN(MAX(0, MAXH.SHIP - HOLDS), TRUNC(EHL / 4))
        HOLDS = HOLDS + SH
        FREE_S = MAX(0, HOLDS - (FOOD + EQUIP + MATL))
        SF = MIN(FREE_S, TRUNC(EFD/4)) ; FREE_S = FREE_S - SF
        SE = MIN(FREE_S, TRUNC(EEQ/4)) ; FREE_S = FREE_S - SE
        SM = MIN(FREE_S, TRUNC(EMT/4))
        FOOD=FOOD+SF ; EFD=EFD-SF ; EQUIP=EQUIP+SE
        EEQ=EEQ-SE   ; MATL=MATL+SM ; EMT=EMT-SM
        IF SH + SF + SE + SM > 0 THEN
          SALV = 'Salvaged +'SH'h (F:'SF' E:'SE' M:'SM')!'
        IF ENPC = 'Y' THEN DO
          BNT = MAX(1000, MIN(15000, INIT_EFG * 3))
          MONEY = MONEY + BNT
          ZMSG = 'VICTORY vs' EH'! +'BNT' cr bounty!' SALV
        END
        ELSE DO
          SQL = "UPDATE TRADER.DEFENSES SET OWNER_UID='ROGUE',POSTURE='4'" ,
            "WHERE OWNER_UID='"EU"'"
          ADDRESS DSNREXX "EXECSQL EXECUTE IMMEDIATE :SQL"
          ZMSG = 'VICTORY vs' EH'!' SALV
        END
        CALL SAVE_SHIP_END
        LEAVE
      END

      IF FIGHTERS <= 0 THEN DO
        CALL HANDLE_DEFEAT EH
        CALL SAVE_SHIP_END
        LEAVE
      END
    END
  END
  RETURN

SAVE_SHIP_END:
  SQL = "UPDATE TRADER.PLAYERS SET FIGHTERS="EFG",ARMOR="EAR"," ,
    "FOOD="EFD",EQUIP="EEQ",MATL="EMT" WHERE USERID='"EU"'"
  ADDRESS DSNREXX "EXECSQL EXECUTE IMMEDIATE :SQL"
  IF ENPC = 'N' & (TOT_AH + TOT_FH > 0) THEN DO
    SQL = "INSERT INTO TRADER.MAILBOX (TO_UID,MSG_TEXT) VALUES ('"EU"'," ,
      "'"HANDLE" hit you in sec "CURSEC" (-"TOT_AH" arm, -"TOT_FH" ftr).')"
    ADDRESS DSNREXX "EXECSQL EXECUTE IMMEDIATE :SQL"
  END
  CALL SAVE_ME
  ADDRESS ISPEXEC "VPUT (ZMSG) SHARED"
  RETURN

HANDLE_DEFEAT:
  PARSE ARG FOE
  CURSEC = 5 ; FIGHTERS = 250 ; CURSEC_CHANGED = 1
  ZMSG = 'Disabled by' FOE'! Emergency tow back to Sol (250 reserve ftrs).'
  RETURN

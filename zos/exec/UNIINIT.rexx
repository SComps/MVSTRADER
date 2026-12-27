/* REXX */
/* ================================================================ */
/* UNIINIT - MVS TRADER BIG BANG FOR z/OS 3.1 (Db2 13 / DSNREXX)    */
/* Populates 122,500 sectors (350x350), ~30k ports, ~6k planets,    */
/* Sol / Earth / Solar System Safe Zone, Cabal Stronghold, & NPCs.  */
/* Usage: %UNIINIT <ssid>   (default: DBD1)                         */
/* ================================================================ */
ARG SSID
SSID = STRIP(TRANSLATE(SSID))
IF SSID = '' THEN SSID = 'DBD1'

MAXROWS = 350
MAXCOLS = 350
CALL RANDOM 0, 1000, RIGHT(TIME('S'), 5)

ADDRESS TSO "SUBCOM DSNREXX"
IF RC <> 0 THEN S_RC = RXSUBCOM('ADD', 'DSNREXX', 'DSNREXX')
ADDRESS DSNREXX "CONNECT" SSID
IF SQLCODE <> 0 THEN DO
  SAY 'UNIINIT: Db2 CONNECT' SSID 'failed, SQLCODE='SQLCODE
  EXIT 16
END

SAY 'MVS TRADER (z/OS Db2) BIG BANG STARTING ON' SSID '...'
T0 = TIME('E')

/* Clear existing universe tables */
TBLS = 'SECTORS PORTS PLANETS DEFENSES NEWS MAILBOX WORLD_CTL'
DO I = 1 TO WORDS(TBLS)
  TB = WORD(TBLS, I)
  SQL = 'DELETE FROM TRADER.'TB
  ADDRESS DSNREXX "EXECSQL EXECUTE IMMEDIATE :SQL"
END
SQL = "DELETE FROM TRADER.PLAYERS WHERE IS_NPC = 'Y'"
ADDRESS DSNREXX "EXECSQL EXECUTE IMMEDIATE :SQL"
ADDRESS DSNREXX "EXECSQL COMMIT"

/* Prepare parameterized INSERT statements (reused for all rows!) */
S_SEC = 'INSERT INTO TRADER.SECTORS' ,
  '(SECT_ID,ROW_NUM,COL_NUM,SYS_NAME,OWNER_UID,BLACKHOLE,LOTTERY)' ,
  'VALUES (?,?,?,?,?,?,?)'
ADDRESS DSNREXX "EXECSQL PREPARE S1 FROM :S_SEC"
IF SQLCODE <> 0 THEN DO ; SAY 'PREPARE S1 ERR:' SQLCODE ; EXIT 12 ; END

S_PRT = 'INSERT INTO TRADER.PORTS' ,
  '(SECT_ID,PORT_NAME,OWNER_UID,FOOD_QTY,FOOD_PRC,' ,
  'EQUIP_QTY,EQUIP_PRC,MATL_QTY,MATL_PRC,PORT_BANK)' ,
  'VALUES (?,?,?,?,?,?,?,?,?,0)'
ADDRESS DSNREXX "EXECSQL PREPARE S2 FROM :S_PRT"
IF SQLCODE <> 0 THEN DO ; SAY 'PREPARE S2 ERR:' SQLCODE ; EXIT 12 ; END

S_PLA = 'INSERT INTO TRADER.PLANETS' ,
  '(SECT_ID,PLAN_NAME,OWNER_UID,POSTURE,FIGHTERS,MINES,GENDEV,' ,
  'FOOD_QTY,EQUIP_QTY,MATL_QTY,PLAN_MONEY,PROD_F,PROD_E,PROD_M)' ,
  'VALUES (?,?,?,?,?,?,?,?,?,?,?,1,1,1)'
ADDRESS DSNREXX "EXECSQL PREPARE S3 FROM :S_PLA"
IF SQLCODE <> 0 THEN DO ; SAY 'PREPARE S3 ERR:' SQLCODE ; EXIT 12 ; END

SOLW.1 = 'Mercury'  ; SOLW.2 = 'Venus'    ; SOLW.3 = 'Mars'
SOLW.4 = 'Jupiter'  ; SOLW.5 = 'Saturn'   ; SOLW.6 = 'Uranus'
SOLW.7 = 'Neptune'  ; SOLW.8 = 'Pluto'    ; SOLW.9 = 'Titan'
SOLW.10 = 'Europa'  ; SOLW.11 = 'Ganymede'; SOLW.12 = 'Callisto'
SOLW.0 = 12

PRT_CNT = 0 ; PLA_CNT = 0 ; SWI = 0 ; SEC_ID = 0

DO R = 1 TO MAXROWS
  DO C = 1 TO MAXCOLS
    SEC_ID = SEC_ID + 1
    IN_SAFE = (R <= 2 & C <= 11)
    SNAME = 'Unnamed System' ; SOWN = '' ; BH = '' ; LOT = ''

    IF SEC_ID = 5 THEN DO
      SNAME = 'Sol' ; SOWN = 'FED'
    END
    ELSE IF IN_SAFE THEN DO
      SNAME = 'Federation Space' ; SOWN = 'FED'
    END
    ELSE DO
      IF RANDOM(1, 200) = 1 THEN BH = '1'
      ELSE IF RANDOM(1, 250) = 1 THEN LOT = '1'
    END

    ADDRESS DSNREXX "EXECSQL EXECUTE S1" ,
      "USING :SEC_ID,:R,:C,:SNAME,:SOWN,:BH,:LOT"

    /* Port generation (~25% of sectors + guaranteed Sol Starport) */
    IF SEC_ID = 5 THEN DO
      PRT_CNT = PRT_CNT + 1
      PN = 'Sol Starport' ; PO = 'FED'
      FQ = 300000 ; FP = 250 ; EQ = 200000 ; EP = 500
      MQ = 200000 ; MP = 400
      ADDRESS DSNREXX "EXECSQL EXECUTE S2" ,
        "USING :SEC_ID,:PN,:PO,:FQ,:FP,:EQ,:EP,:MQ,:MP"
    END
    ELSE IF BH = '' & RANDOM(1, 4) = 1 THEN DO
      PRT_CNT = PRT_CNT + 1
      PN = 'Port' PRT_CNT ; PO = ''
      FQ = RANDOM(50, 450) * 1000 ; FP = RANDOM(100, 450)
      EQ = RANDOM(50, 450) * 1000 ; EP = RANDOM(150, 650)
      MQ = RANDOM(50, 450) * 1000 ; MP = RANDOM(120, 550)
      ADDRESS DSNREXX "EXECSQL EXECUTE S2" ,
        "USING :SEC_ID,:PN,:PO,:FQ,:FP,:EQ,:EP,:MQ,:MP"
    END

    /* Planet generation (~5% of sectors + Earth + Solar System) */
    IF SEC_ID = 5 THEN DO
      PLA_CNT = PLA_CNT + 1
      PN = 'Earth' ; PO = 'FED' ; PP = '0'
      PF = 0 ; PM = 0 ; PG = 0
      PFD = 500000 ; PEQ = 500000 ; PMT = 500000 ; PMN = 0
      ADDRESS DSNREXX "EXECSQL EXECUTE S3" ,
        "USING :SEC_ID,:PN,:PO,:PP,:PF,:PM,:PG,:PFD,:PEQ,:PMT,:PMN"
    END
    ELSE IF BH = '' & RANDOM(1, 20) = 1 THEN DO
      PLA_CNT = PLA_CNT + 1
      IF IN_SAFE THEN DO
        SWI = SWI + 1
        IF SWI <= SOLW.0 THEN PN = SOLW.SWI
        ELSE PN = 'Sol Outpost' SWI
        PO = 'FED' ; PP = '0' ; PF = 0 ; PM = 0 ; PG = 0
      END
      ELSE DO
        PN = 'Planet' PLA_CNT ; PO = '' ; PP = '0'
        PF = RANDOM(500, 15000) ; PM = RANDOM(0, 100) ; PG = 0
      END
      PFD = RANDOM(50, 500) * 1000 ; PEQ = RANDOM(50, 500) * 1000
      PMT = RANDOM(50, 500) * 1000 ; PMN = RANDOM(10, 250) * 1000
      ADDRESS DSNREXX "EXECSQL EXECUTE S3" ,
        "USING :SEC_ID,:PN,:PO,:PP,:PF,:PM,:PG,:PFD,:PEQ,:PMT,:PMN"
    END
  END
  /* Commit once per row (350 sectors) for speed & low log usage */
  ADDRESS DSNREXX "EXECSQL COMMIT"
  IF R // 35 = 0 THEN
    SAY '  Progress:' TRUNC((R * 100) / MAXROWS)'% (Row' R'/'MAXROWS')'
END

/* Seed Cabal Stronghold in Sector 85085 */
SQL = "INSERT INTO TRADER.DEFENSES" ,
  "(SECT_ID,OWNER_UID,POSTURE,FIGHTERS,MINES)" ,
  "VALUES (85085,'CABAL','4',2000,50)"
ADDRESS DSNREXX "EXECSQL EXECUTE IMMEDIATE :SQL"

/* Seed World Control row */
TODAY = DATE('S')
SQL = "INSERT INTO TRADER.WORLD_CTL" ,
  "(CTL_ID,TICK_NUM,WAND_SEC,MKT_TREND,LAST_DATE)" ,
  "VALUES (1,0,0,0,'"TODAY"')"
ADDRESS DSNREXX "EXECSQL EXECUTE IMMEDIATE :SQL"

/* Seed 6 NPC Patrols */
NPC.1 = 'Space Pirate'     ; NPC.2 = 'Mercenary Scout'
NPC.3 = 'Rogue Corvette'   ; NPC.4 = 'Syndicate Raider'
NPC.5 = 'Bounty Hunter'    ; NPC.6 = 'Void Marauder'
DO I = 1 TO 6
  NUID = 'NPC'I
  NSEC = ((RANDOM(3, 350) - 1) * 350) + RANDOM(1, 350)
  NFGT = RANDOM(1500, 6000)
  SQL = "INSERT INTO TRADER.PLAYERS" ,
    "(USERID,IS_NPC,HANDLE,TEAM_ID,SHIP_CLASS,SHIP_NAME," ,
    "HOLDS,MONEY,FIGHTERS,ARMOR,CUR_SEC,WELC_SEEN) VALUES (" ,
    "'"NUID"','Y','"NPC.I"',99,1,'"NPC.I"',100,15000," ,
    NFGT",50,"NSEC",'Y')"
  ADDRESS DSNREXX "EXECSQL EXECUTE IMMEDIATE :SQL"
END

SQL = "INSERT INTO TRADER.NEWS (NEWS_TEXT) VALUES" ,
  "('Big Bang complete! Sol (Sector 5) & Cabal (85085) active.')"
ADDRESS DSNREXX "EXECSQL EXECUTE IMMEDIATE :SQL"
ADDRESS DSNREXX "EXECSQL COMMIT"
ADDRESS DSNREXX "DISCONNECT"

ELAP = FORMAT(TIME('E') - T0, , 2)
SAY 'BIG BANG COMPLETE in' ELAP 'seconds!'
SAY '  Sectors:' SEC_ID ' Ports:' PRT_CNT ' Planets:' PLA_CNT
EXIT 0

/* REXX */
/* ===================================================================== */
/* TRDRTICK - MVS TRADER WORLD SIMULATION STARTED TASK (STC)             */
/* Runs in batch/STC via PGM=BREXX (no TSO/FSS required).                */
/* PARM:  EVERY <mins>   (default: EVERY 60)                             */
/*        AT <HHMM>      (e.g. AT 0200 for nightly 02:00)                */
/*        ONCE           (run one tick and exit)                         */
/* Stop cleanly from MVS console with:  P TRDRTICK                       */
/* ===================================================================== */
ARG SCHED
SCHED = STRIP(TRANSLATE(SCHED))
IF SCHED = '' THEN SCHED = 'EVERY 60'

PARSE VALUE SCHED WITH SMODE SVAL
IF SMODE <> 'EVERY' & SMODE <> 'AT' & SMODE <> 'ONCE' THEN DO
   SMODE = 'EVERY'
   SVAL = 60
END
IF SMODE = 'EVERY' THEN DO
   IF \DATATYPE(SVAL, 'W') | SVAL < 1 THEN SVAL = 60
END
IF SMODE = 'AT' THEN DO
   IF LENGTH(SVAL) <> 4 | \DATATYPE(SVAL, 'W') THEN SVAL = '0200'
END

MAXROWS = 350
MAXCOLS = 350
MAXSECTORS = MAXROWS * MAXCOLS
CALL RANDOM 0, 1000, RIGHT(TIME('LONG'), 6)

/* Define record structures matching TRADER.rexx */
OFFS = DCL('$DEFINE', 'SECTOR')
OFFS = DCL('SECKEY', 1, 20, 'CHAR')
OFFS = DCL('SECTID', , 8, 'CHAR')
OFFS = DCL('ROW', , 4, 'CHAR')
OFFS = DCL('COL', , 4, 'CHAR')
OFFS = DCL('KPLANET', , 20, 'CHAR')
OFFS = DCL('SYSNAME', , 30, 'CHAR')
OFFS = DCL('KPORT', , 20, 'CHAR')
OFFS = DCL('OWNER', , 6, 'CHAR')
OFFS = DCL('BLACKHOLE', , 1, 'CHAR')
OFFS = DCL('LOTTERY', , 1, 'CHAR')

OFFS = DCL('$DEFINE', 'PORT')
OFFS = DCL('PORKEY', 1, 20, 'CHAR')
OFFS = DCL('TPORT', , 6, 'CHAR')
OFFS = DCL('TNAME', , 30, 'CHAR')
OFFS = DCL('TROW', , 4, 'CHAR')
OFFS = DCL('TCOL', , 4, 'CHAR')
OFFS = DCL('TOWNER', , 8, 'CHAR')
OFFS = DCL('TFOOD', , 18, 'CHAR')
OFFS = DCL('TFPRICE', , 18, 'CHAR')
OFFS = DCL('TEQUIP', , 18, 'CHAR')
OFFS = DCL('TEPRICE', , 18, 'CHAR')
OFFS = DCL('TMATL', , 18, 'CHAR')
OFFS = DCL('TMPRICE', , 18, 'CHAR')
OFFS = DCL('TBANK', , 18, 'CHAR')

OFFS = DCL('$DEFINE', 'PLANET')
OFFS = DCL('PLAKEY', 1, 20, 'CHAR')
OFFS = DCL('PLANET', , 5, 'CHAR')
OFFS = DCL('PNAME', , 30, 'CHAR')
OFFS = DCL('PSECT', , 8, 'CHAR')
OFFS = DCL('PROW', , 4, 'CHAR')
OFFS = DCL('PCOL', , 4, 'CHAR')
OFFS = DCL('POWNER', , 8, 'CHAR')
OFFS = DCL('PGENDEV', , 3, 'CHAR')
OFFS = DCL('PFIGHTERS', , 18, 'CHAR')
OFFS = DCL('PMINES', , 18, 'CHAR')
OFFS = DCL('PPOSTURE', , 1, 'CHAR')
OFFS = DCL('PFOOD', , 18, 'CHAR')
OFFS = DCL('PEQUIP', , 18, 'CHAR')
OFFS = DCL('PMATL', , 18, 'CHAR')
OFFS = DCL('PMONEY', , 20, 'CHAR')
OFFS = DCL('PPROD_F', , 3, 'CHAR')
OFFS = DCL('PPROD_E', , 3, 'CHAR')
OFFS = DCL('PPROD_M', , 3, 'CHAR')

OFFS = DCL('$DEFINE', 'DEFENSE')
OFFS = DCL('DEFKEY', 1, 20, 'CHAR')
OFFS = DCL('DROW', , 4, 'CHAR')
OFFS = DCL('DCOL', , 4, 'CHAR')
OFFS = DCL('DOWNER', , 8, 'CHAR')
OFFS = DCL('DPOSTURE', , 1, 'CHAR')
OFFS = DCL('DFIGHTERS', , 15, 'CHAR')
OFFS = DCL('DMINES', , 15, 'CHAR')
OFFS = DCL('DNUKE', , 1, 'CHAR')
OFFS = DCL('DNUKE_FOR', , 6, 'CHAR')
OFFS = DCL('DBOOT', , 1, 'CHAR')

OFFS = DCL('$DEFINE', 'PLWORK')
OFFS = DCL('WPLRKEY', 1, 20, 'CHAR')
OFFS = DCL('WUSERID', , 8, 'CHAR')
OFFS = DCL('WTEAM', , 4, 'CHAR')
OFFS = DCL('WSCORE', , 8, 'CHAR')
OFFS = DCL('WHANDLE', , 30, 'CHAR')
OFFS = DCL('WSHIP', , 3, 'CHAR')
OFFS = DCL('WSHIP_NAME', , 30, 'CHAR')
OFFS = DCL('WHOLDS', , 9, 'CHAR')
OFFS = DCL('WFOOD', , 9, 'CHAR')
OFFS = DCL('WEQUIP', , 9, 'CHAR')
OFFS = DCL('WMATL', , 9, 'CHAR')
OFFS = DCL('WMONEY', , 15, 'CHAR')
OFFS = DCL('WFIGHTERS', , 10, 'CHAR')
OFFS = DCL('WMINES', , 10, 'CHAR')
OFFS = DCL('WGENDEV', , 3, 'CHAR')
OFFS = DCL('WNUKES', , 3, 'CHAR')
OFFS = DCL('WBOOTS', , 3, 'CHAR')
OFFS = DCL('WMODERATED', , 1, 'CHAR')
OFFS = DCL('WSUSPEND', , 1, 'CHAR')
OFFS = DCL('WCURSEC', , 8, 'CHAR')
OFFS = DCL('WAUTOPAY', , 1, 'CHAR')
OFFS = DCL('WWELC', , 1, 'CHAR')
OFFS = DCL('WARMOR', , 6, 'CHAR')

OFFS = DCL('$DEFINE', 'BANK')
OFFS = DCL('BNKKEY', 1, 20, 'CHAR')
OFFS = DCL('BUSERID', , 8, 'CHAR')
OFFS = DCL('BSAVINGS', , 18, 'CHAR')
OFFS = DCL('BLOAN', , 18, 'CHAR')
OFFS = DCL('BCREDIT', , 6, 'CHAR')
OFFS = DCL('BTICKS', , 6, 'CHAR')

OFFS = DCL('$DEFINE', 'WORLDCTL')
OFFS = DCL('CTLKEY', 1, 20, 'CHAR')
OFFS = DCL('TICKNUM', , 8, 'CHAR')
OFFS = DCL('WANDSEC', , 8, 'CHAR')
OFFS = DCL('MKTTREND', , 4, 'CHAR')
OFFS = DCL('LASTDATE', , 8, 'CHAR')

NPCNAME.1 = 'Space Pirate'
NPCNAME.2 = 'Mercenary Scout'
NPCNAME.3 = 'Rogue Corvette'
NPCNAME.4 = 'Syndicate Raider'
NPCNAME.5 = 'Bounty Hunter'
NPCNAME.6 = 'Void Marauder'
NPCNAME.0 = 6

CALL WTO 'TRD001I TRDRTICK STARTED - MODE=' || SMODE || ' ' || SVAL
SAY 'TRD001I TRDRTICK STARTED - MODE=' || SMODE || ' ' || SVAL

IF SMODE = 'ONCE' THEN DO
   CALL RUN_TICK
   CALL WTO 'TRD009I TRDRTICK COMPLETE (ONCE)'
   EXIT 0
END

LAST_AT_DATE = ''
WAIT_SECS = 0
INTERVAL_SECS = SVAL * 60

/* Main STC loop: wake every 10s to check P TRDRTICK (STCSTOP) */
DO FOREVER
   IF STCSTOP() = 1 THEN LEAVE

   DUE = 0
   IF SMODE = 'EVERY' THEN DO
      IF WAIT_SECS >= INTERVAL_SECS THEN DO
         DUE = 1
         WAIT_SECS = 0
      END
   END
   ELSE IF SMODE = 'AT' THEN DO
      NOW_HM = LEFT(TRANSLATE(TIME(), '', ':'), 4)
      TODAY_S = DATE('S')
      IF NOW_HM = SVAL & LAST_AT_DATE <> TODAY_S THEN DO
         DUE = 1
         LAST_AT_DATE = TODAY_S
      END
   END

   IF DUE = 1 THEN CALL RUN_TICK

   IF STCSTOP() = 1 THEN LEAVE
   CALL WAIT 10000
   WAIT_SECS = WAIT_SECS + 10
END

CALL WTO 'TRD009I TRDRTICK STOPPED BY OPERATOR'
SAY 'TRD009I TRDRTICK STOPPED BY OPERATOR'
EXIT 0

RUN_TICK:
   /* Open VSAM with brief retries in case an active player is mid-write */
   ADDRESS MVS
   OPENED = 0
   DO TRY = 1 TO 15
      "VSAMIO OPEN UNISET (UPDATE"
      IF RC = 0 THEN DO
         OPENED = 1
         LEAVE
      END
      IF STCSTOP() = 1 THEN RETURN
      CALL WAIT 2000
   END
   IF OPENED = 0 THEN DO
      CALL WTO 'TRD004W TRDRTICK SKIPPED TICK - UNISET BUSY'
      RETURN
   END

   CALL LOAD_CTL
   TICKNUM = STRIP(TICKNUM) + 1
   /* Shift galactic market trend gently (-1, 0, +1) */
   MKTTREND = RANDOM(0, 2) - 1
   LASTDATE = DATE('S')

   CALL ENSURE_SOL
   CALL MAINTAIN_STRONGHOLD
   CALL MOVE_WANDERER
   CALL MOVE_NPCS
   CALL PRODUCE_PLANETS
   CALL UPDATE_PORTS
   CALL UPDATE_BANKS
   CALL SPAWN_LOTTERY
   CALL POST_TICK_NEWS
   CALL SAVE_CTL

   "VSAMIO CLOSE UNISET"
   MSG = 'TRD002I TICK ' || TICKNUM || ' OK - WANDERER SEC ' || STRIP(WANDSEC) || ' PORTS:' || P_UPD || ' BANKS:' || B_UPD
   CALL WTO MSG
   SAY MSG
   RETURN

LOAD_CTL:
   CKEY = FIXKEY('CTL_WORLD')
   CREC = ''
   "VSAMIO READ UNISET (KEY " || CKEY || " VAR CREC"
   IF RC = 0 & LEFT(CREC, 20) = CKEY THEN DO
      CALL SPLITRECORD 'WORLDCTL', CREC
      IF \DATATYPE(STRIP(TICKNUM), 'W') THEN TICKNUM = 0
      IF \DATATYPE(STRIP(WANDSEC), 'W') THEN WANDSEC = 0
   END
   ELSE DO
      CALL SPLITRECORD 'WORLDCTL', ''
      CTLKEY = CKEY
      TICKNUM = 0
      WANDSEC = 0
      MKTTREND = 0
      LASTDATE = DATE('S')
   END
   RETURN

SAVE_CTL:
   CTLKEY = FIXKEY('CTL_WORLD')
   CREC = LEFT(SETRECORD('WORLDCTL'), 256)
   "VSAMIO READ UNISET (KEY " || CTLKEY || " UPDATE VAR DUMMY"
   "VSAMIO WRITE UNISET (KEY " || CTLKEY || " VAR CREC"
   RETURN

MOVE_WANDERER:
   WKEY = FIXKEY('PLA_WANDERER')
   /* Unlink from previous sector if present */
   IF STRIP(WANDSEC) > 0 THEN DO
      OLDSECKEY = FIXKEY('SEC' || STRIP(WANDSEC))
      SREC = ''
      "VSAMIO READ UNISET (KEY " || OLDSECKEY || " UPDATE VAR SREC"
      IF RC = 0 THEN DO
         CALL SPLITRECORD 'SECTOR', SREC
         IF STRIP(KPLANET) = WKEY THEN DO
            KPLANET = ''
            SREC = LEFT(SETRECORD('SECTOR'), 256)
            "VSAMIO WRITE UNISET (KEY " || OLDSECKEY || " VAR SREC"
         END
      END
   END

   /* Find a new sector without an existing planet (outside Safe Zone) */
   NEWSEC = 0
   DO ATT = 1 TO 40
      CAND = RANDOM(1, MAXSECTORS)
      IF IS_SAFEZONE(CAND) THEN ITERATE
      SKEY = FIXKEY('SEC' || CAND)
      SREC = ''
      "VSAMIO READ UNISET (KEY " || SKEY || " UPDATE VAR SREC"
      IF RC = 0 THEN DO
         CALL SPLITRECORD 'SECTOR', SREC
         IF STRIP(KPLANET) = '' THEN DO
            KPLANET = WKEY
            SREC = LEFT(SETRECORD('SECTOR'), 256)
            "VSAMIO WRITE UNISET (KEY " || SKEY || " VAR SREC"
            NEWSEC = CAND
            WROW = STRIP(ROW)
            WCOL = STRIP(COL)
            LEAVE
         END
      END
   END
   IF NEWSEC = 0 THEN RETURN

   /* Stock The Wanderer with rich resources */
   CALL SPLITRECORD 'PLANET', ''
   PLAKEY    = WKEY
   PLANET    = 99999
   PNAME     = 'The Wanderer'
   PSECT     = NEWSEC
   PROW      = WROW
   PCOL      = WCOL
   POWNER    = '0'
   PGENDEV   = 2
   PFIGHTERS = RANDOM(2000, 8000)
   PMINES    = RANDOM(100, 500)
   PPOSTURE  = '0'
   PFOOD     = RANDOM(250000, 750000)
   PEQUIP    = RANDOM(250000, 750000)
   PMATL     = RANDOM(250000, 750000)
   PMONEY    = RANDOM(100000, 300000)
   PREC = LEFT(SETRECORD('PLANET'), 256)
   "VSAMIO READ UNISET (KEY " || WKEY || " UPDATE VAR DUMMY"
   "VSAMIO WRITE UNISET (KEY " || WKEY || " VAR PREC"
   WANDSEC = NEWSEC
   RETURN

MOVE_NPCS:
   /* Roam 6 NPC fighter patrols; respawn defeated ones */
   DO NI = 1 TO NPCNAME.0
      NKEY = FIXKEY('PLY_NPC' || NI)
      NREC = ''
      "VSAMIO READ UNISET (KEY " || NKEY || " UPDATE VAR NREC"
      IF RC = 0 & LEFT(NREC, 20) = NKEY THEN DO
         CALL SPLITRECORD 'PLWORK', NREC
         IF \DATATYPE(STRIP(WFIGHTERS), 'W') | STRIP(WFIGHTERS) <= 0 THEN DO
            WFIGHTERS = RANDOM(1500, 6000)
            WCURSEC = PICK_UNSAFE()
         END
         ELSE DO
            NR = TRUNC((STRIP(WCURSEC) - 1) / MAXCOLS) + 1
            NC = ((STRIP(WCURSEC) - 1) // MAXCOLS) + 1
            NR = MAX(1, MIN(MAXROWS, NR + RANDOM(0, 10) - 5))
            NC = MAX(1, MIN(MAXCOLS, NC + RANDOM(0, 10) - 5))
            CANDS = ((NR - 1) * MAXCOLS) + NC
            IF IS_SAFEZONE(CANDS) THEN CANDS = PICK_UNSAFE()
            WCURSEC = CANDS
         END
      END
      ELSE DO
         CALL SPLITRECORD 'PLWORK', ''
         WPLRKEY   = NKEY
         WUSERID   = 'NPC' || NI
         WTEAM     = 99
         WSCORE    = 0
         WHANDLE   = NPCNAME.NI
         WSHIP     = 1
         WSHIP_NAME = NPCNAME.NI
         WHOLDS    = 100
         WFOOD     = 0
         WEQUIP    = 0
         WMATL     = 0
         WMONEY    = RANDOM(5000, 25000)
         WFIGHTERS = RANDOM(1500, 6000)
         WMINES    = 0
         WGENDEV   = 0
         WNUKES    = 0
         WBOOTS    = 0
         WMODERATED = 'N'
         WSUSPEND  = 'N'
         WCURSEC   = PICK_UNSAFE()
         WAUTOPAY  = 'N'
         WWELC     = 'N'
      END
      NREC = LEFT(SETRECORD('PLWORK'), 256)
      "VSAMIO WRITE UNISET (KEY " || NKEY || " VAR NREC"
   END
   RETURN

UPDATE_PORTS:
   /* Sample ~300 random sectors and adjust port prices & stock */
   P_UPD = 0
   DO PI = 1 TO 300
      SKEY = FIXKEY('SEC' || RANDOM(1, MAXSECTORS))
      SREC = ''
      "VSAMIO READ UNISET (KEY " || SKEY || " VAR SREC"
      IF RC <> 0 THEN ITERATE
      CALL SPLITRECORD 'SECTOR', SREC
      IF STRIP(KPORT) = '' THEN ITERATE
      PKEY = STRIP(KPORT)
      PREC = ''
      "VSAMIO READ UNISET (KEY " || PKEY || " UPDATE VAR PREC"
      IF RC <> 0 | LEFT(PREC, 20) <> PKEY THEN ITERATE
      CALL SPLITRECORD 'PORT', PREC

      TFPRICE = DRIFT_PRICE(STRIP(TFPRICE))
      TEPRICE = DRIFT_PRICE(STRIP(TEPRICE))
      TMPRICE = DRIFT_PRICE(STRIP(TMPRICE))
      TFOOD   = RESTOCK(STRIP(TFOOD))
      TEQUIP  = RESTOCK(STRIP(TEQUIP))
      TMATL   = RESTOCK(STRIP(TMATL))

      PREC = LEFT(SETRECORD('PORT'), 256)
      "VSAMIO WRITE UNISET (KEY " || PKEY || " VAR PREC"
      P_UPD = P_UPD + 1
   END
   RETURN

DRIFT_PRICE:
   ARG CURP
   IF \DATATYPE(CURP, 'W') | CURP < 50 THEN CURP = 200
   PCT = RANDOM(0, 20) - 10 + (MKTTREND * 4)
   NEWP = TRUNC((CURP * (100 + PCT)) / 100)
   RETURN MAX(50, MIN(5000, NEWP))

RESTOCK:
   ARG CURS
   IF \DATATYPE(CURS, 'W') THEN CURS = 10000
   IF CURS < 250000 THEN
      CURS = CURS + RANDOM(5000, 25000)
   RETURN MIN(500000, CURS)

UPDATE_BANKS:
   /* Apply +2% savings interest and +8% loan interest to all BNK* records */
   B_UPD = 0
   DROP BKEYS.
   BKEYS.0 = 0
   "VSAMIO LOCATE UNISET (KEY BNK"
   IF RC = 0 THEN DO FOREVER
      BREC = ''
      "VSAMIO READ UNISET (NEXT VAR BREC"
      IF RC <> 0 | LEFT(BREC, 3) <> 'BNK' THEN LEAVE
      BC = BKEYS.0 + 1
      BKEYS.BC = LEFT(BREC, 20)
      BKEYS.0 = BC
   END
   DO BI = 1 TO BKEYS.0
      BK = BKEYS.BI
      BREC = ''
      "VSAMIO READ UNISET (KEY " || BK || " UPDATE VAR BREC"
      IF RC <> 0 | LEFT(BREC, 20) <> BK THEN ITERATE
      CALL SPLITRECORD 'BANK', BREC
      IF DATATYPE(STRIP(BSAVINGS), 'W') & STRIP(BSAVINGS) > 0 THEN
         BSAVINGS = TRUNC((STRIP(BSAVINGS) * 102) / 100)
      IF DATATYPE(STRIP(BLOAN), 'W') & STRIP(BLOAN) > 0 THEN DO
         BLOAN = TRUNC((STRIP(BLOAN) * 108) / 100)
         BTICKS = STRIP(BTICKS) + 1
         IF BTICKS > 12 THEN
            BCREDIT = MAX(100, STRIP(BCREDIT) - 15)
         IF BTICKS > 20 THEN
            CALL DISPATCH_BOUNTY STRIP(BUSERID)
      END
      BREC = LEFT(SETRECORD('BANK'), 256)
      "VSAMIO WRITE UNISET (KEY " || BK || " VAR BREC"
      B_UPD = B_UPD + 1
   END
   RETURN

SPAWN_LOTTERY:
   SKEY = FIXKEY('SEC' || RANDOM(1, MAXSECTORS))
   SREC = ''
   "VSAMIO READ UNISET (KEY " || SKEY || " UPDATE VAR SREC"
   IF RC = 0 THEN DO
      CALL SPLITRECORD 'SECTOR', SREC
      IF STRIP(LOTTERY) = '' & STRIP(BLACKHOLE) = '' THEN DO
         LOTTERY = '1'
         SREC = LEFT(SETRECORD('SECTOR'), 256)
         "VSAMIO WRITE UNISET (KEY " || SKEY || " VAR SREC"
      END
   END
   RETURN

DISPATCH_BOUNTY:
   /* Send Bounty Hunter NPC (PLY_NPC5) to an overdue debtor's sector */
   ARG DEBTOR
   DKEY = FIXKEY('PLY' || DEBTOR)
   DREC = ''
   "VSAMIO READ UNISET (KEY " || DKEY || " VAR DREC"
   IF RC <> 0 | LEFT(DREC, 20) <> DKEY THEN RETURN
   CALL SPLITRECORD 'PLWORK', DREC
   TSEC = STRIP(WCURSEC)
   IF \DATATYPE(TSEC, 'W') | TSEC < 1 | IS_SAFEZONE(TSEC) THEN RETURN

   BKEY = FIXKEY('PLY_NPC5')
   BREC = ''
   "VSAMIO READ UNISET (KEY " || BKEY || " UPDATE VAR BREC"
   IF RC = 0 & LEFT(BREC, 20) = BKEY THEN DO
      CALL SPLITRECORD 'PLWORK', BREC
      WCURSEC = TSEC
      IF STRIP(WFIGHTERS) < 4000 THEN WFIGHTERS = 4000
      BREC = LEFT(SETRECORD('PLWORK'), 256)
      "VSAMIO WRITE UNISET (KEY " || BKEY || " VAR BREC"
      CALL STC_NEWS 'Bounty Hunter dispatched after ' || DEBTOR || ' for overdue loan!'
      CALL STC_MAIL DEBTOR, 'BANK ALERT: Bounty Hunter dispatched to sec ' || TSEC || ' for overdue loan!'
   END
   RETURN

MAINTAIN_STRONGHOLD:
   /* Maintain conquerable Cabal Stronghold in deep space (Sector 85085) */
   SH_SEC = 85085
   SH_KEY = FIXKEY('DEF' || SH_SEC)
   SH_REC = ''
   "VSAMIO READ UNISET (KEY " || SH_KEY || " UPDATE VAR SH_REC"
   IF RC = 0 & LEFT(SH_REC, 20) = SH_KEY THEN DO
      CALL SPLITRECORD 'DEFENSE', SH_REC
      IF STRIP(DOWNER) = 'CABAL' THEN DO
         CF = STRIP(DFIGHTERS)
         IF \DATATYPE(CF, 'W') | CF <= 0 THEN DO
            DFIGHTERS = 1500
            CALL STC_NEWS 'Intelligence: Cabal Invasion Fleet regrouped at Sector 85085!'
         END
         ELSE IF CF < 2000 THEN
            DFIGHTERS = MIN(2000, CF + 250)
         SH_REC = LEFT(SETRECORD('DEFENSE'), 256)
         "VSAMIO WRITE UNISET (KEY " || SH_KEY || " VAR SH_REC"
      END
   END
   ELSE DO
      CALL SPLITRECORD 'DEFENSE', ''
      DEFKEY = SH_KEY ; DROW = 244 ; DCOL = 35
      DOWNER = 'CABAL' ; DPOSTURE = '4' ; DFIGHTERS = 2000 ; DMINES = 50
      SH_REC = LEFT(SETRECORD('DEFENSE'), 256)
      "VSAMIO WRITE UNISET (KEY " || SH_KEY || " VAR SH_REC"
      CALL STC_NEWS 'Alert: Cabal Stronghold detected in Sector 85085 (50,000 cr bounty)!'
   END
   RETURN

PRODUCE_PLANETS:
   /* Generate commodities on player-owned planets based on productivity */
   DROP PKEYS.
   PKEYS.0 = 0
   "VSAMIO LOCATE UNISET (KEY PLA"
   IF RC = 0 THEN DO FOREVER
      PREC = ''
      "VSAMIO READ UNISET (NEXT VAR PREC"
      IF RC <> 0 | LEFT(PREC, 3) <> 'PLA' THEN LEAVE
      IF LEFT(PREC, 12) = 'PLA_WANDERER' THEN ITERATE
      CALL SPLITRECORD 'PLANET', PREC
      PO = STRIP(POWNER)
      IF PO <> '' & PO <> '0' & PO <> 'FED' THEN DO
         PC = PKEYS.0 + 1
         PKEYS.PC = LEFT(PREC, 20)
         PKEYS.0 = PC
      END
   END
   DO PI = 1 TO PKEYS.0
      PK = PKEYS.PI
      PREC = ''
      "VSAMIO READ UNISET (KEY " || PK || " UPDATE VAR PREC"
      IF RC <> 0 | LEFT(PREC, 20) <> PK THEN ITERATE
      CALL SPLITRECORD 'PLANET', PREC
      PF = STRIP(PPROD_F) ; IF \DATATYPE(PF, 'W') | PF < 1 THEN PF = 1
      PE = STRIP(PPROD_E) ; IF \DATATYPE(PE, 'W') | PE < 1 THEN PE = 1
      PM = STRIP(PPROD_M) ; IF \DATATYPE(PM, 'W') | PM < 1 THEN PM = 1
      PFOOD  = ADD_PROD(STRIP(PFOOD), PF)
      PEQUIP = ADD_PROD(STRIP(PEQUIP), PE)
      PMATL  = ADD_PROD(STRIP(PMATL), PM)
      PREC = LEFT(SETRECORD('PLANET'), 256)
      "VSAMIO WRITE UNISET (KEY " || PK || " VAR PREC"
   END
   RETURN

ADD_PROD:
   ARG AP_CUR, AP_RATE
   IF \DATATYPE(AP_CUR, 'W') THEN AP_CUR = 0
   AP_CAP = AP_RATE * 50000
   IF AP_CUR < AP_CAP THEN RETURN AP_CUR + (AP_RATE * 500)
   RETURN MIN(9999999, AP_CUR + (AP_RATE * 50))

STC_MAIL:
   PARSE ARG SM_TO, SM_TXT
   SM_TO = LEFT(STRIP(TRANSLATE(SM_TO)), 8)
   IF SM_TO = '' THEN RETURN
   SM_SEQ = TRANSLATE(TIME(), '', ':') || RIGHT(RANDOM(0, 99), 2, '0')
   SM_KEY = FIXKEY('MSG' || SM_TO || '_' || SM_SEQ)
   SM_REC = LEFT(SM_KEY || LEFT(TIME(), 5) || ' ' || SM_TXT, 256)
   "VSAMIO WRITE UNISET (KEY " || SM_KEY || " VAR SM_REC"
   RETURN

POST_TICK_NEWS:
   SELECT
      WHEN MKTTREND > 0 THEN MSTR = 'Market BOOM (+prices)'
      WHEN MKTTREND < 0 THEN MSTR = 'Market SLUMP (-prices)'
      OTHERWISE MSTR = 'Markets steady'
   END
   IF STRIP(WANDSEC) > 0 THEN DO
      WR = TRUNC((STRIP(WANDSEC) - 1) / MAXCOLS) + 1
      WC = ((STRIP(WANDSEC) - 1) // MAXCOLS) + 1
      QR1 = MAX(1, TRUNC((WR - 1) / 50) * 50 + 1)
      QR2 = MIN(MAXROWS, QR1 + 49)
      QC1 = MAX(1, TRUNC((WC - 1) / 50) * 50 + 1)
      QC2 = MIN(MAXCOLS, QC1 + 49)
      CALL STC_NEWS 'Rumor: The Wanderer near (' || QR1 || '-' || QR2 || ',' || QC1 || '-' || QC2 || '). ' || MSTR
   END
   ELSE
      CALL STC_NEWS 'Galactic Economy Update: ' || MSTR
   RETURN

STC_NEWS:
   PARSE ARG NTEXT
   NSEQ = DATE('S') || TRANSLATE(TIME(), '', ':') || RIGHT(RANDOM(0, 99), 2, '0')
   NKEY = FIXKEY('NWS' || NSEQ)
   NREC = LEFT(NKEY || LEFT(TIME(), 5) || ' ' || NTEXT, 256)
   "VSAMIO WRITE UNISET (KEY " || NKEY || " VAR NREC"
   RETURN

FIXKEY:
   ARG INKEY
   INKEY = SUBSTR(INKEY, 1, 20, '_')
   RETURN TRANSLATE(INKEY, '_', ' ')

IS_SAFEZONE:
   /* Sectors 1-10 and their immediate 8-way surrounds (rows 1-2, cols 1-11) */
   ARG SZ_SEC
   SZ_SEC = STRIP(SZ_SEC)
   IF \DATATYPE(SZ_SEC, 'W') | SZ_SEC < 1 THEN RETURN 0
   SZ_R = TRUNC((SZ_SEC - 1) / MAXCOLS) + 1
   SZ_C = ((SZ_SEC - 1) // MAXCOLS) + 1
   RETURN (SZ_R <= 2 & SZ_C <= 11)

PICK_UNSAFE:
   DO FOREVER
      PU_S = RANDOM(1, MAXSECTORS)
      IF \IS_SAFEZONE(PU_S) THEN RETURN PU_S
   END

ENSURE_SOL:
   /* Ensure Sector 5 has Earth + Sol Starport and Safe Zone has no BH */
   S5KEY = FIXKEY('SEC5')
   S5REC = ''
   "VSAMIO READ UNISET (KEY " || S5KEY || " UPDATE VAR S5REC"
   IF RC = 0 THEN DO
      CALL SPLITRECORD 'SECTOR', S5REC
      IF STRIP(SYSNAME) <> 'Sol' | STRIP(KPLANET) <> FIXKEY('PLA5') | STRIP(KPORT) <> FIXKEY('POR5') THEN DO
         SYSNAME = 'Sol' ; OWNER = 'FED' ; BLACKHOLE = ''
         KPLANET = FIXKEY('PLA5') ; KPORT = FIXKEY('POR5')
         S5REC = LEFT(SETRECORD('SECTOR'), 256)
         "VSAMIO WRITE UNISET (KEY " || S5KEY || " VAR S5REC"

         CALL SPLITRECORD 'PLANET', ''
         PLAKEY = FIXKEY('PLA5') ; PLANET = 1 ; PNAME = 'Earth'
         PSECT = 5 ; PROW = 1 ; PCOL = 5 ; POWNER = 'FED'
         PGENDEV = 0 ; PFIGHTERS = 0 ; PMINES = 0 ; PPOSTURE = '0'
         PFOOD = 500000 ; PEQUIP = 500000 ; PMATL = 500000 ; PMONEY = 0
         PREC = LEFT(SETRECORD('PLANET'), 256)
         "VSAMIO READ UNISET (KEY " || PLAKEY || " UPDATE VAR DUMMY"
         "VSAMIO WRITE UNISET (KEY " || PLAKEY || " VAR PREC"

         CALL SPLITRECORD 'PORT', ''
         PORKEY = FIXKEY('POR5') ; TPORT = 5 ; TNAME = 'Sol Starport'
         TROW = 1 ; TCOL = 5 ; TOWNER = 'FED'
         TFOOD = 300000 ; TFPRICE = 250 ; TEQUIP = 200000 ; TEPRICE = 500
         TMATL = 200000 ; TMPRICE = 400 ; TBANK = 0
         POREC = LEFT(SETRECORD('PORT'), 256)
         "VSAMIO READ UNISET (KEY " || PORKEY || " UPDATE VAR DUMMY"
         "VSAMIO WRITE UNISET (KEY " || PORKEY || " VAR POREC"
      END
   END

   /* Name any other Safe Zone planets after Solar System worlds */
   SOLW.1 = 'Mercury' ; SOLW.2 = 'Venus' ; SOLW.3 = 'Mars'
   SOLW.4 = 'Jupiter' ; SOLW.5 = 'Saturn' ; SOLW.6 = 'Uranus'
   SOLW.7 = 'Neptune' ; SOLW.8 = 'Pluto' ; SOLW.9 = 'Titan'
   SOLW.10 = 'Europa' ; SOLW.11 = 'Ganymede' ; SOLW.12 = 'Callisto'
   SOLW.0 = 12
   SWI = 0
   DO SR = 1 TO 2
      DO SC = 1 TO 11
         SSEC = ((SR - 1) * MAXCOLS) + SC
         IF SSEC = 5 THEN ITERATE
         SK = FIXKEY('SEC' || SSEC)
         SREC = ''
         "VSAMIO READ UNISET (KEY " || SK || " UPDATE VAR SREC"
         IF RC <> 0 THEN ITERATE
         CALL SPLITRECORD 'SECTOR', SREC
         CHANGED_S = 0
         IF STRIP(BLACKHOLE) <> '' THEN DO ; BLACKHOLE = '' ; CHANGED_S = 1 ; END
         IF STRIP(OWNER) <> 'FED' THEN DO
            OWNER = 'FED'
            IF SSEC <= 10 THEN SYSNAME = 'Sol Federation Space'
            ELSE SYSNAME = 'Sol Outer Rim'
            CHANGED_S = 1
         END
         IF CHANGED_S = 1 THEN DO
            SREC = LEFT(SETRECORD('SECTOR'), 256)
            "VSAMIO WRITE UNISET (KEY " || SK || " VAR SREC"
         END
         IF STRIP(KPLANET) <> '' THEN DO
            PK = STRIP(KPLANET)
            PREC = ''
            "VSAMIO READ UNISET (KEY " || PK || " UPDATE VAR PREC"
            IF RC = 0 & LEFT(PREC, 20) = PK THEN DO
               CALL SPLITRECORD 'PLANET', PREC
               SWI = (SWI // SOLW.0) + 1
               IF LEFT(STRIP(PNAME), 7) = 'Planet ' | STRIP(POWNER) <> 'FED' THEN DO
                  PNAME = SOLW.SWI
                  POWNER = 'FED'
                  PPOSTURE = '0'
                  PFIGHTERS = 0
                  PREC = LEFT(SETRECORD('PLANET'), 256)
                  "VSAMIO WRITE UNISET (KEY " || PK || " VAR PREC"
               END
            END
         END
      END
   END
   RETURN

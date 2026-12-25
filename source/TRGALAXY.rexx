/* REXX */
/* GALACTIC HUB: NEWS, LEADERBOARD, BOOKMARKS, MY PLANETS, CORPORATIONS */
ARG GAL_DIRECT
GAL_DIRECT = STRIP(TRANSLATE(GAL_DIRECT))
SELECT
   WHEN GAL_DIRECT = 'NEWS' THEN DO ; CALL SHOW_NEWS ; RETURN ; END
   WHEN GAL_DIRECT = 'SCORES' THEN DO ; CALL SHOW_SCORES ; RETURN ; END
   WHEN GAL_DIRECT = 'BMK' THEN DO ; CALL SHOW_BOOKMARKS ; RETURN ; END
   WHEN GAL_DIRECT = 'PLANETS' THEN DO ; CALL SHOW_MYPLANETS ; RETURN ; END
   WHEN GAL_DIRECT = 'TEAM' THEN DO ; CALL SHOW_CORP ; RETURN ; END
   OTHERWISE NOP
END

GMSG = COPIES(' ', 75)
GLEAVING = 0
DO WHILE GLEAVING = 0
   ADDRESS FSS
   CALL FSSCLOSE
   CALL FSSINIT
   CALL FSSTITLE 'GALACTIC NETWORK HUB (' || STRIP(UID) || ')', #PROT
   CALL FSSTEXT '1. Galactic News & Wanderer Rumors', 5, 4, , #PROT + #YELLOW
   CALL FSSTEXT '2. Hall of Fame / Trader Leaderboard', 6, 4, , #PROT + #GREEN
   CALL FSSTEXT '3. Sector Bookmarks (save & autopilot by name: A <name>)', 7, 4, , #PROT + #TURQ
   CALL FSSTEXT '4. My Planets (list & autopilot to owned planets)', 8, 4, , #PROT + #WHITE
   CALL FSSTEXT '5. Corporation / Team (current Team: ' || STRIP(TEAM) || ')', 9, 4, , #PROT + #WHITE
   CALL FSSTEXT 'Select option (1-5):', 13, 4, , #PROT + #GREEN
   CALL FSSFIELD 'ZGSEL', 13, 26, 1, #YELLOW + #USCORE, ''
   CALL FSSTEXT '<ENTER> Open   <PFK03> Return to Ship Status', 22, 4, , #PROT + #PINK
   CALL FSSTEXT LEFT(GMSG, 75), 24, 3, , #PROT + #YELLOW
   GMSG = COPIES(' ', 75)
   CALL FSSCURSOR 'ZGSEL'

   GK = FSSREFRESH()
   GSEL = STRIP(FSSFGET('ZGSEL'))
   CALL FSSCLOSE

   SELECT
      WHEN GK = #PFK03 THEN GLEAVING = 1
      WHEN GK = #ENTER THEN DO
         SELECT
            WHEN GSEL = '1' THEN CALL SHOW_NEWS
            WHEN GSEL = '2' THEN CALL SHOW_SCORES
            WHEN GSEL = '3' THEN DO
               CALL SHOW_BOOKMARKS
               IF STRIP(GETG('GAL_AUTO')) <> '' THEN GLEAVING = 1
            END
            WHEN GSEL = '4' THEN DO
               CALL SHOW_MYPLANETS
               IF STRIP(GETG('GAL_AUTO')) <> '' THEN GLEAVING = 1
            END
            WHEN GSEL = '5' THEN CALL SHOW_CORP
            OTHERWISE IF GSEL <> '' THEN GMSG = 'Enter 1 to 5.'
         END
      END
      OTHERWISE NOP
   END
END

GAUTO = STRIP(GETG('GAL_AUTO'))
IF GAUTO <> '' THEN DO
   CALL SETG 'GAL_AUTO', ''
   CALL AUTOPILOT GAUTO
END
RETURN

SHOW_NEWS:
   DROP NEWSL.
   NEWSL.0 = 0
   ADDRESS TSO
   "VSAMIO OPEN UNISET (READ"
   IF RC = 0 THEN DO
      "VSAMIO LOCATE UNISET (KEY NWS"
      IF RC = 0 THEN DO FOREVER
         NREC = ''
         "VSAMIO READ UNISET (NEXT VAR NREC"
         IF RC <> 0 | LEFT(NREC, 3) <> 'NWS' THEN LEAVE
         NC = NEWSL.0 + 1
         NEWSL.NC = STRIP(SUBSTR(NREC, 21))
         NEWSL.0 = NC
      END
      "VSAMIO CLOSE UNISET"
   END
   ADDRESS FSS
   CALL FSSINIT
   CALL FSSTITLE 'GALACTIC NEWS NETWORK', #PROT + #YELLOW
   IF NEWSL.0 = 0 THEN
      CALL FSSTEXT '(No galactic news yet - run TRDRTICK or make history!)', 5, 3, , #PROT + #TURQ
   ELSE DO
      START_I = MAX(1, NEWSL.0 - 15)
      ROW_N = 4
      DO NI = NEWSL.0 TO START_I BY -1
         CALL FSSTEXT LEFT(NEWSL.NI, 74), ROW_N, 3, , #PROT + #WHITE
         ROW_N = ROW_N + 1
      END
   END
   CALL FSSTEXT 'Press any key to return', 23, 3, , #PROT + #PINK
   CALL FSSREFRESH()
   CALL FSSCLOSE
   RETURN

SHOW_SCORES:
   DROP BMAP.
   BMAP. = 0
   ADDRESS TSO
   "VSAMIO OPEN UNISET (READ"
   IF RC <> 0 THEN RETURN
   /* Load savings/loans per user */
   "VSAMIO LOCATE UNISET (KEY BNK"
   IF RC = 0 THEN DO FOREVER
      BREC = ''
      "VSAMIO READ UNISET (NEXT VAR BREC"
      IF RC <> 0 | LEFT(BREC, 3) <> 'BNK' THEN LEAVE
      CALL SPLITRECORD 'BANK', BREC
      BU = STRIP(BUSERID)
      IF DATATYPE(STRIP(BSAVINGS), 'W') THEN BMAP.BU.SAV = STRIP(BSAVINGS)
      ELSE BMAP.BU.SAV = 0
      IF DATATYPE(STRIP(BLOAN), 'W') THEN BMAP.BU.LN = STRIP(BLOAN)
      ELSE BMAP.BU.LN = 0
   END

   OFFS = DCL('$DEFINE', 'SCOREROW')
   OFFS = DCL('SC_UID', 1, 9, 'CHAR')
   OFFS = DCL('SC_HND', , 20, 'CHAR')
   OFFS = DCL('SC_NET', , 14, 'CHAR')
   OFFS = DCL('SC_FGT', , 10, 'CHAR')
   OFFS = DCL('SC_HLD', , 8, 'CHAR')
   OFFS = DCL('SC_TM', , 6, 'CHAR')
   SC_UID = 'USERID' ; SC_HND = 'TRADER' ; SC_NET = 'NET WORTH'
   SC_FGT = 'FIGHTERS' ; SC_HLD = 'HOLDS' ; SC_TM = 'TEAM'
   SHEADER = SETRECORD('SCOREROW')

   DROP BUFFER.
   BUFFER.0 = 0
   "VSAMIO LOCATE UNISET (KEY PLY"
   IF RC = 0 THEN DO FOREVER
      PREC = ''
      "VSAMIO READ UNISET (NEXT VAR PREC"
      IF RC <> 0 | LEFT(PREC, 3) <> 'PLY' THEN LEAVE
      IF LEFT(PREC, 7) = 'PLY_NPC' THEN ITERATE
      CALL SPLITRECORD 'PLWORK', PREC
      PU = STRIP(WUSERID)
      NET = STRIP(WMONEY) + BMAP.PU.SAV - BMAP.PU.LN + (STRIP(WFIGHTERS) * 5) + (STRIP(WHOLDS) * 200)
      SC_UID = PU
      SC_HND = LEFT(STRIP(WHANDLE), 19)
      SC_NET = RIGHT(NET, 12)
      SC_FGT = RIGHT(STRIP(WFIGHTERS), 9)
      SC_HLD = RIGHT(STRIP(WHOLDS), 6)
      SC_TM  = RIGHT(STRIP(WTEAM), 4)
      BC = BUFFER.0 + 1
      BUFFER.BC = SETRECORD('SCOREROW')
      BUFFER.0 = BC
   END
   "VSAMIO CLOSE UNISET"

   ADDRESS FSS
   CALL FSSINIT
   _screen.footer = 'Galactic Hall of Fame   PFK03=EXIT'
   _screen.color.List2 = #YELLOW
   _screen.color.Top2 = #WHITE
   CALL FMTLIST 0, '_', SHEADER, , 'Scores'
   RETURN

SHOW_BOOKMARKS:
   BMKPREF = TRANSLATE('BMK' || LEFT(STRIP(UID), 8) || '_', '_', ' ')
   CALL SETG 'GAL_AUTO', ''
   BMMSG = COPIES(' ', 75)
   DO FOREVER
      DROP BNAMES. BSECS.
      BNAMES.0 = 0
      ADDRESS TSO
      "VSAMIO OPEN UNISET (READ"
      IF RC = 0 THEN DO
         "VSAMIO LOCATE UNISET (KEY " || BMKPREF
         IF RC = 0 THEN DO FOREVER
            BREC = ''
            "VSAMIO READ UNISET (NEXT VAR BREC"
            IF RC <> 0 | LEFT(BREC, LENGTH(BMKPREF)) <> BMKPREF THEN LEAVE
            BC = BNAMES.0 + 1
            BNAMES.BC = STRIP(TRANSLATE(SUBSTR(BREC, 13, 8), ' ', '_'))
            BSECS.BC  = STRIP(SUBSTR(BREC, 21))
            BNAMES.0 = BC
            IF BC >= 10 THEN LEAVE
         END
         "VSAMIO CLOSE UNISET"
      END

      ADDRESS FSS
      CALL FSSINIT
      CALL FSSTITLE 'SECTOR BOOKMARKS (USE "A <NAME>" TO AUTOPILOT)', #PROT
      CALL FSSTEXT 'Name      Sector (Description)', 3, 3, , #PROT + #WHITE
      IF BNAMES.0 = 0 THEN
         CALL FSSTEXT '(No bookmarks yet - save current sector below!)', 5, 3, , #PROT + #TURQ
      ELSE DO BI = 1 TO BNAMES.0
         CALL FSSTEXT LEFT(BNAMES.BI, 8), 4 + BI, 3, , #PROT + #YELLOW
         CALL FSSTEXT LEFT(BSECS.BI, 60), 4 + BI, 13, , #PROT + #GREEN
      END
      CALL FSSTEXT 'Bookmark Name (1-8):', 16, 3, , #PROT + #GREEN
      CALL FSSFIELD 'ZBN', 16, 25, 8, #YELLOW + #USCORE, ''
      CALL FSSTEXT 'Sector:', 16, 38, , #PROT + #GREEN
      CALL FSSFIELD 'ZBS', 16, 47, 8, #YELLOW + #USCORE, STRIP(CURSEC) || ' '
      CALL FSSTEXT 'Note:', 18, 3, , #PROT + #GREEN
      CALL FSSFIELD 'ZBT', 18, 13, 45, #YELLOW + #USCORE, STRIP(SYSNAME) || ' '
      CALL FSSTEXT '<ENTER> Autopilot   <PF4> Save   <PF5> Delete   <PF3> Back', 22, 3, , #PROT + #PINK
      CALL FSSTEXT LEFT(BMMSG, 75), 24, 3, , #PROT + #YELLOW
      BMMSG = COPIES(' ', 75)
      CALL FSSCURSOR 'ZBN'

      BK = FSSREFRESH()
      BN = STRIP(TRANSLATE(FSSFGET('ZBN')))
      BS = STRIP(FSSFGET('ZBS'))
      BT = STRIP(FSSFGET('ZBT'))
      CALL FSSCLOSE

      SELECT
         WHEN BK = #PFK03 THEN RETURN
         WHEN BK = #PFK04 THEN DO
            IF BN = '' | \DATATYPE(BS, 'W') | BS < 1 | BS > MAXSECTORS THEN
               BMMSG = 'Enter a bookmark name (1-8) and valid sector.'
            ELSE DO
               BKEY = FIXKEY('BMK' || LEFT(STRIP(UID), 8) || '_' || LEFT(BN, 8))
               BREC = LEFT(BKEY || BS || ' ' || BT, 256)
               ADDRESS TSO
               "VSAMIO OPEN UNISET (UPDATE"
               "VSAMIO READ UNISET (KEY " || BKEY || " UPDATE VAR DUMMY"
               "VSAMIO WRITE UNISET (KEY " || BKEY || " VAR BREC"
               "VSAMIO CLOSE UNISET"
               ADDRESS FSS
               BMMSG = 'Saved bookmark ' || BN || ' -> sector ' || BS || '.'
            END
         END
         WHEN BK = #PFK05 THEN DO
            IF BN = '' THEN BMMSG = 'Enter a bookmark name to delete.'
            ELSE DO
               BKEY = FIXKEY('BMK' || LEFT(STRIP(UID), 8) || '_' || LEFT(BN, 8))
               ADDRESS TSO
               "VSAMIO OPEN UNISET (UPDATE"
               "VSAMIO DELETE UNISET (KEY " || BKEY
               "VSAMIO CLOSE UNISET"
               ADDRESS FSS
               BMMSG = 'Deleted bookmark ' || BN || '.'
            END
         END
         WHEN BK = #ENTER THEN DO
            IF BN <> '' THEN DO
               BSEC = RESOLVE_BMK(BN)
               IF BSEC <> '' THEN DO
                  CALL SETG 'GAL_AUTO', BSEC
                  RETURN
               END
               BMMSG = 'Bookmark ' || BN || ' not found.'
            END
         END
         OTHERWISE NOP
      END
   END
   RETURN

SHOW_MYPLANETS:
   CALL SETG 'GAL_AUTO', ''
   OFFS = DCL('$DEFINE', 'MYPLROW')
   OFFS = DCL('MP_SEC', 1, 9, 'CHAR')
   OFFS = DCL('MP_NAM', , 24, 'CHAR')
   OFFS = DCL('MP_FGT', , 12, 'CHAR')
   OFFS = DCL('MP_BNK', , 14, 'CHAR')
   OFFS = DCL('MP_OWN', , 10, 'CHAR')
   MP_SEC = 'SECTOR' ; MP_NAM = 'PLANET NAME' ; MP_FGT = 'FIGHTERS'
   MP_BNK = 'BANK' ; MP_OWN = 'OWNER'
   PHEADER = SETRECORD('MYPLROW')

   DROP BUFFER.
   BUFFER.0 = 0
   ADDRESS TSO
   "VSAMIO OPEN UNISET (READ"
   IF RC = 0 THEN DO
      "VSAMIO LOCATE UNISET (KEY PLA"
      IF RC = 0 THEN DO FOREVER
         PREC = ''
         "VSAMIO READ UNISET (NEXT VAR PREC"
         IF RC <> 0 | LEFT(PREC, 3) <> 'PLA' THEN LEAVE
         CALL SPLITRECORD 'PLANET', PREC
         IF STRIP(POWNER) = STRIP(UID) THEN DO
            MP_SEC = STRIP(PSECT)
            MP_NAM = LEFT(STRIP(PNAME), 23)
            MP_FGT = RIGHT(STRIP(PFIGHTERS), 10)
            MP_BNK = RIGHT(STRIP(PMONEY), 12)
            MP_OWN = STRIP(POWNER)
            BC = BUFFER.0 + 1
            BUFFER.BC = SETRECORD('MYPLROW')
            BUFFER.0 = BC
         END
      END
      "VSAMIO CLOSE UNISET"
   END
   IF BUFFER.0 = 0 THEN DO
      GMSG = 'You do not own any planets yet.'
      RETURN
   END
   ADDRESS FSS
   CALL FSSINIT
   _screen.footer = 'Line cmds: A/G=Autopilot to planet   PFK03=EXIT'
   _screen.color.List2 = #YELLOW
   _screen.color.Top2 = #WHITE
   CALL FMTLIST 1, '_', PHEADER, , 'MyPl'
   RETURN

MYPL_A:
MYPL_G:
MYPL_S:
   CALL SETG 'GAL_AUTO', WORD(ARG(1), 1)
   RETURN 4

SHOW_CORP:
   ADDRESS FSS
   CALL FSSINIT
   CALL FSSTITLE 'CORPORATIONS / TEAMS', #PROT
   CALL FSSTEXT 'Your current Team / Corp ID: ' || STRIP(TEAM) || ' (0 = Independent)', 4, 3, , #PROT + #YELLOW
   CALL FSSTEXT 'Members of the same Team (1-98) share safe passage past TEAM', 6, 3, , #PROT + #TURQ
   CALL FSSTEXT 'DEFENSIVE planets and sector defenses.', 7, 3, , #PROT + #TURQ
   CALL FSSTEXT 'New Team ID (0 to leave, 1-98 to join):', 10, 3, , #PROT + #GREEN
   CALL FSSFIELD 'ZTEAM', 10, 44, 2, #YELLOW + #USCORE, STRIP(TEAM) || ' '
   CALL FSSTEXT '<ENTER> Update Team   <PFK03> Cancel', 22, 3, , #PROT + #PINK
   CALL FSSCURSOR 'ZTEAM'
   TK = FSSREFRESH()
   NT = STRIP(FSSFGET('ZTEAM'))
   CALL FSSCLOSE
   IF TK <> #ENTER THEN RETURN
   IF \DATATYPE(NT, 'W') | NT < 0 | NT > 98 THEN DO
      GMSG = 'Team ID must be 0 (Independent) or 1 to 98.'
      RETURN
   END
   TEAM = NT
   CALL UPDATEUSER
   IF NT = 0 THEN GMSG = 'You are now flying Independent (Team 0).'
   ELSE GMSG = 'You have joined Corporation / Team ' || NT || '!'
   RETURN

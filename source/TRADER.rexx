/* REXX */
/* MVS TRADER - Main Game Driver */
ARG P1 P2

/* Seed PRNG once at startup */
CALL RANDOM 0, 1000, RIGHT(TIME('LONG'), 6)

/* Universe Record Structures */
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

OFFS = DCL('$DEFINE', 'PLAYER')
OFFS = DCL('PLRKEY', 1, 20, 'CHAR')
OFFS = DCL('USERID', , 8, 'CHAR')
OFFS = DCL('TEAM', , 4, 'CHAR')
OFFS = DCL('SCORE', , 8, 'CHAR')
OFFS = DCL('HANDLE', , 30, 'CHAR')
OFFS = DCL('SHIP', , 3, 'CHAR')
OFFS = DCL('SHIP_NAME', , 30, 'CHAR')
OFFS = DCL('HOLDS', , 9, 'CHAR')
OFFS = DCL('FOOD', , 9, 'CHAR')
OFFS = DCL('EQUIP', , 9, 'CHAR')
OFFS = DCL('MATL', , 9, 'CHAR')
OFFS = DCL('MONEY', , 15, 'CHAR')
OFFS = DCL('FIGHTERS', , 10, 'CHAR')
OFFS = DCL('MINES', , 10, 'CHAR')
OFFS = DCL('GENDEV', , 3, 'CHAR')
OFFS = DCL('NUKES', , 3, 'CHAR')
OFFS = DCL('BOOTS', , 3, 'CHAR')
OFFS = DCL('MODERATED', , 1, 'CHAR')
OFFS = DCL('SUSPEND', , 1, 'CHAR')
OFFS = DCL('CURSEC', , 8, 'CHAR')
OFFS = DCL('AUTOPAY', , 1, 'CHAR')
OFFS = DCL('WELC', , 1, 'CHAR')
OFFS = DCL('ARMOR', , 6, 'CHAR')

/* PLWORK is a scratch record for inspecting/updating another player */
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

MAXROWS = 350
MAXCOLS = 350
MAXSECTORS = MAXROWS * MAXCOLS
LEAVING = 0
ERRMSG = COPIES(' ', 79)
MACQ.0 = 0
MACQ_POS = 1
MAC_RUNNING = 0
HIST.0 = 0

CALL IMPORT FSSAPI

P1 = STRIP(TRANSLATE(P1))
P2 = STRIP(TRANSLATE(P2))
SHOWTITLE = 1
USROVERRIDE = ''
IF P1 = 'NOTITLE' THEN DO
   SHOWTITLE = 0
   USROVERRIDE = P2
END
ELSE DO
   USROVERRIDE = P1
   IF P2 = 'NOTITLE' THEN SHOWTITLE = 0
END

IF USROVERRIDE = '' | USROVERRIDE = 'NULL' THEN
   UID = STRIP(SYSVAR('SYSUID'))
ELSE
   UID = USROVERRIDE

IF SHOWTITLE = 1 THEN DO
   IF TRTITLE() = 8 THEN EXIT 0
END

CALL OPENDSN

/* Load existing player or register a new one */
CALL READUSER
DO WHILE NEWUSER = 1
   CALL NEWUSER
   CALL CONFIRMNEW
   CALL WRITEUSER
END
IF STRIP(WELC) <> 'N' THEN
   CALL WELCOME
CALL CHECK_MAIL

/* Main game loop */
DO WHILE LEAVING = 0
   MYSECTOR = STRIP(CURSEC)
   CALL READSECTOR MYSECTOR
   CALL CHKSECT
   CALL TRSECTOR
   /* Re-read in case TRSECTOR moved the player (e.g. black hole) */
   IF STRIP(CURSEC) <> MYSECTOR THEN DO
      MYSECTOR = STRIP(CURSEC)
      CALL READSECTOR MYSECTOR
   END
   CALL STATUS
END

CALL ENDPROG
EXIT 0

WELCOME:
   ADDRESS FSS
   CALL FSSINIT
   CALL FSSTITLE "MVS TRADER V2R0M0", #PROT + #WHITE + #REVERSE
   CALL FSSTEXT "Written in BREXX/370 for MVS 3.8j", 2, 1, , #PROT + #TURQ
   CALL FSSTEXT " This game is completely open source.  You may use, copy and distribute", 4, 1, , #PROT + #TURQ
   CALL FSSTEXT " this code in whatever means you like provided your own modifications", 5, 1, , #PROT + #TURQ
   CALL FSSTEXT " maintain these terms.", 6, 1, , #PROT + #TURQ
   CALL FSSTEXT " A special thanks to all the great people in the", 8, 1, , #PROT + #TURQ
   CALL FSSTEXT "Mainframe Enthusiasts", 8, 50, , #PROT + #YELLOW + #BLINK
   CALL FSSTEXT " Discord Server.  If you get a chance, stop in and you'll find friendly", 9, 1, , #PROT + #TURQ
   CALL FSSTEXT " and helpful individuals willing to get you started on your own", 10, 1, , #PROT + #TURQ
   CALL FSSTEXT " mainframe adventure.", 11, 1, , #PROT + #TURQ
   CALL FSSTEXT " While this game is based on old BBS door games, it DOES     in any way", 13, 1, , #PROT + #TURQ
   CALL FSSTEXT "NOT", 13, 58, , #PROT + #WHITE + #USCORE
   CALL FSSTEXT " share code, functionality or data structures.  This game is not", 14, 1, , #PROT + #TURQ
   CALL FSSTEXT " affiliated with or associated with any of those products and their", 15, 1, , #PROT + #TURQ
   CALL FSSTEXT " authors in any way.", 16, 1, , #PROT + #TURQ
   CALL FSSTEXT " Have fun, and enjoy the game.", 18, 1, , #PROT + #TURQ
   CALL FSSTEXT " --ScottJ (westdalefarmer@gmail.com)", 19, 1, , #PROT + #TURQ
   CALL FSSTEXT "PRESS <ENTER> TO BEGIN", 21, 2, , #PROT + #RED + #USCORE + #REVERSE
   DO FOREVER
      RKEY = FSSREFRESH()
      IF RKEY = #ENTER THEN LEAVE
   END
   WELC = 'N'
   CALL UPDATEUSER
   CALL FSSCLOSE
   RETURN

NEWUSER:
   ADDRESS FSS
   CALL FSSINIT
   CALL FSSTITLE 'WELCOME TO TRADER(MVS)', #PROT + #WHITE
   CALL FSSTEXT 'This is your first time running TRADER.', 3, 3, , #PROT
   CALL FSSTEXT 'Please choose the name you will be known by.', 6, 3, , #PROT + #YELLOW
   CALL FSSTEXT 'Player name:', 8, 3, , #PROT + #YELLOW
   CALL FSSTEXT 'Ship name:', 9, 3, , #PROT + #YELLOW
   CALL FSSTEXT 'Your new ship will have 100 holds, and an initial defense force', 11, 3, , #PROT + #GREEN
   CALL FSSTEXT 'of 10,000 fighters.', 12, 3, , #PROT + #GREEN
   CALL FSSTEXT 'You will also start with 50,000 credits in your bank account.', 13, 3, , #PROT + #GREEN
   CALL FSSTEXT 'A special shout out to all the fantastic folks on the Mainframe', 15, 3, , #PROT + #WHITE
   CALL FSSTEXT 'Enthusiasts server on Discord.  Without their support and', 16, 3, , #PROT + #WHITE
   CALL FSSTEXT 'encouragement this game would not be possible.', 17, 3, , #PROT + #WHITE
   CALL FSSTEXT '<ENTER> CONTINUE   <PFK03> EXIT', 23, 3, , #PROT + #WHITE
   CALL FSSFIELD 'Z_PLNAME', 8, 16, 30, #PINK, UID
   CALL FSSFIELD 'Z_SHNAME', 9, 16, 30, #PINK, 'Starship MVS Blue'
   CALL FSSCURSOR 'Z_PLNAME'
   DO FOREVER
      RET = FSSREFRESH()
      IF RET = #PFK03 THEN CALL ENDPROG
      PlayerName = STRIP(FSSFGET('Z_PLNAME'))
      ShipName = STRIP(FSSFGET('Z_SHNAME'))
      IF RET = #ENTER THEN DO
         IF PlayerName = '' | ShipName = '' THEN DO
            CALL FSSZERRSM 'NAMES CANNOT BE BLANK'
            ITERATE
         END
         LEAVE
      END
   END
   CALL FSSCLOSE
   RETURN

CONFIRMNEW:
   ADDRESS FSS
   CALL FSSINIT
   CALL FSSTITLE "CONFIRM YOUR PLAYER DETAILS", #PROT
   CALL FSSTEXT "Username:", 4, 3, , #PROT + #GREEN
   CALL FSSTEXT "  Player:", 5, 3, , #PROT + #GREEN
   CALL FSSTEXT "    Ship:", 6, 3, , #PROT + #GREEN
   CALL FSSTEXT UID, 4, 13, , #PROT + #WHITE
   CALL FSSFIELD 'Z_PLNAME', 5, 13, 30, #WHITE, PlayerName
   CALL FSSFIELD 'Z_SHNAME', 6, 13, 30, #WHITE, ShipName
   CALL FSSCURSOR 'Z_PLNAME'
   CALL FSSTEXT 'Make any changes to this information and press ENTER', 14, 3, , #PROT + #RED
   CALL FSSTEXT 'Press PFK03 to cancel.  This will not register you, and', 15, 3, , #PROT + #RED
   CALL FSSTEXT 'will exit this game.', 16, 3, , #PROT + #RED
   DO FOREVER
      RET = FSSREFRESH()
      IF RET = #PFK03 THEN CALL ENDPROG
      PlayerName = STRIP(FSSFGET('Z_PLNAME'))
      ShipName = STRIP(FSSFGET('Z_SHNAME'))
      IF RET = #ENTER THEN DO
         IF PlayerName = '' | ShipName = '' THEN DO
            CALL FSSZERRSM 'NAMES CANNOT BE BLANK'
            ITERATE
         END
         LEAVE
      END
   END
   NEWUSER = 0
   CALL FSSCLOSE
   RETURN

CHANGESHIPNAME:
   ADDRESS FSS
   CALL FSSCLOSE
   CALL FSSINIT
   CALL FSSTITLE 'GALACTIC SHIP REGISTRY', #PROT
   CALL FSSTEXT 'Ship name:', 5, 5, , #PROT + #GREEN
   CALL FSSTEXT ' NEW name:', 7, 5, , #PROT + #GREEN
   CALL FSSTEXT ShipName, 5, 20, , #PROT + #TURQ
   CALL FSSFIELD 'ZNEWNAME', 7, 20, 30, #YELLOW, ShipName
   CALL FSSCURSOR 'ZNEWNAME'
   CALL FSSTEXT '<ENTER> SET NEW NAME, <PFK03> CANCEL', 23, 1, , #PROT + #WHITE
   DO FOREVER
      RKEY = FSSREFRESH()
      IF RKEY = #PFK03 THEN LEAVE
      IF RKEY = #ENTER THEN DO
         NEWSH = STRIP(FSSFGET('ZNEWNAME'))
         IF NEWSH = '' THEN DO
            CALL FSSZERRSM 'NAME CANNOT BE BLANK'
            ITERATE
         END
         ShipName = NEWSH
         SHIP_NAME = ShipName
         CALL UPDATEUSER
         LEAVE
      END
   END
   CALL FSSCLOSE
   RETURN

STATUS:
   ADDRESS FSS
   CALL FSSCLOSE
   CALL FSSINIT
   CALL FSSTITLE 'SHIP STATUS (' || ShipName || ')', #PROT
   CALL FSSCOMMAND 2
   CALL FSSTEXT 'Player:', 3, 1, , #PROT + #GREEN
   CALL FSSTEXT PlayerName, 3, 9, , #PROT + #YELLOW
   CALL FSSTEXT '  Ship:', 3, 40, , #PROT + #GREEN
   CALL FSSTEXT ShipName, 3, 49, , #PROT + #YELLOW
   CALL FSSTEXT 'Sector:', 4, 40, , #PROT + #GREEN
   rowcol = '(' || STRIP(ROW) || ',' || STRIP(COL) || ')'
   CALL FSSTEXT MYSECTOR || ' ' || rowcol, 4, 49, , #PROT + #YELLOW
   CALL FSSTEXT 'System:', 5, 40, , #PROT + #GREEN
   IF IS_SAFEZONE(MYSECTOR) THEN
      CALL FSSTEXT LEFT(STRIP(SYSNAME) || ' (SAFE)', 30), 5, 49, , #PROT + #GREEN
   ELSE
      CALL FSSTEXT STRIP(SYSNAME), 5, 49, , #PROT + #PINK
   CALL FSSTEXT ' Money:', 4, 1, , #PROT + #GREEN
   CALL FSSTEXT STRIP(MONEY), 4, 9, , #PROT + #YELLOW
   CALL FSSTEXT ' Holds:', 5, 1, , #PROT + #GREEN
   CALL FSSTEXT STRIP(HOLDS), 5, 9, , #PROT + #YELLOW
   CALL FSSTEXT '   Food:', 6, 9, , #PROT + #GREEN
   CALL FSSTEXT STRIP(FOOD), 6, 20, , #PROT + #YELLOW
   CALL FSSTEXT 'Equipment:', 7, 7, , #PROT + #GREEN
   CALL FSSTEXT STRIP(EQUIP), 7, 20, , #PROT + #YELLOW
   CALL FSSTEXT 'Material:', 8, 8, , #PROT + #GREEN
   CALL FSSTEXT STRIP(MATL), 8, 20, , #PROT + #YELLOW
   CALL FSSTEXT '       Fighters:', 10, 1, , #PROT + #GREEN
   CALL FSSTEXT STRIP(FIGHTERS), 10, 20, , #PROT + #YELLOW
   CALL FSSTEXT '          Mines:', 11, 1, , #PROT + #GREEN
   CALL FSSTEXT STRIP(MINES), 11, 20, , #PROT + #YELLOW
   CALL FSSTEXT 'Genesis Devices:', 12, 1, , #PROT + #GREEN
   CALL FSSTEXT STRIP(GENDEV), 12, 20, , #PROT + #YELLOW
   CALL FSSTEXT '          Nukes:', 13, 1, , #PROT + #GREEN
   CALL FSSTEXT STRIP(NUKES), 13, 20, , #PROT + #YELLOW
   CALL FSSTEXT '          Boots:', 14, 1, , #PROT + #GREEN
   CALL FSSTEXT STRIP(BOOTS), 14, 20, , #PROT + #YELLOW
   CALL FSSTEXT '          Armor:', 15, 1, , #PROT + #GREEN
   CALL FSSTEXT STRIP(ARMOR), 15, 20, , #PROT + #YELLOW
   CALL FSSTEXT 'Trading lanes lead to the following sectors', 21, 1, , #PROT + #GREEN
   CALL FSSTEXT GETEXITS(), 22, 1, , #PROT + #YELLOW
   CALL FSSTEXT 'PF1:Hlp PF3:Qt PF4:Prt PF5:Pln PF6:Scn PF7:Aut PF8:Bnk PF9:Shp PF10:Mc PF11:Gal', 23, 1, , #PROT + #PINK
   CALL FSSTEXT 'PORT:', 17, 40, , #PROT + #GREEN
   CALL FSSTEXT 'PLANET:', 18, 40, , #PROT + #GREEN
   IF STRIP(KPORT) = '' THEN DO
      CALL FSSTEXT 'NO PORT', 17, 48, , #PROT + #BLUE
   END
   ELSE DO
      CALL PORTMARKET
      CALL FSSTEXT 'PORT REPORT', 16, 5, , #PROT + #RED
      CALL FSSTEXT STRIP(TNAME), 17, 48, , #PROT + #YELLOW + #BLINK
      CALL FSSTEXT PORTLINE1, 17, 5, , #PROT + #WHITE
      CALL FSSTEXT PORTLINE2, 18, 5, , #PROT + #WHITE
      CALL FSSTEXT PORTLINE3, 19, 5, , #PROT + #WHITE
   END
   IF STRIP(KPLANET) = '' THEN
      CALL FSSTEXT 'No planet', 18, 48, , #PROT + #BLUE
   ELSE
      CALL FSSTEXT STRIP(PNAME), 18, 48, , #PROT + #RED + #BLINK

   CALL SMSCAN
   CALL FSSTEXT '   7     8     9', 7, 40, , #PROT + #WHITE
   CALL FSSTEXT '4', 11, 38, , #PROT + #WHITE
   CALL FSSTEXT '6', 11, 60, , #PROT + #WHITE
   CALL FSSTEXT '   1     2     3', 15, 40, , #PROT + #WHITE
   CALL FSSTEXT SSCAN.1, 8, 40, , #PROT + #TURQ
   CALL FSSTEXT SSCAN.2, 9, 40, , #PROT + #TURQ
   CALL FSSTEXT SSCAN.3, 10, 40, , #PROT + #TURQ
   CALL FSSTEXT SSCAN.4, 11, 40, , #PROT + #TURQ
   CALL FSSTEXT SSCAN.5, 12, 40, , #PROT + #TURQ
   CALL FSSTEXT SSCAN.6, 13, 40, , #PROT + #TURQ
   CALL FSSTEXT SSCAN.7, 14, 40, , #PROT + #TURQ
   CALL FSSTEXT '@:Plnt P:Port $:Lot B:BH *:Own', 16, 40, , #PROT + #GREEN
   IF FSSHEIGHT() >= 38 THEN CALL MOD4_PANEL
   CALL FSSCURSOR 'ZCMD'
   CALL FSSTEXT LEFT(ERRMSG, 79), 24, 1, , #PROT + #WHITE + #BLINK
   ERRMSG = COPIES(' ', 79)

   IF MACQ_POS <= MACQ.0 THEN DO
      CALL MACRO_POP ''
      RKEY = MAC_KEY
      MYCMD = MAC_VAL
   END
   ELSE DO
      MAC_RUNNING = 0
      RKEY = FSSREFRESH()
      MYCMD = FSSFGET('ZCMD')
      /* Record interactive gameplay inputs (skip Help/Macro/Quit/Replay) */
      S_UP = STRIP(TRANSLATE(MYCMD))
      S_W1 = WORD(S_UP, 1)
      IF RKEY <> #PFK01 & RKEY <> #PFK03 & RKEY <> #PFK10 &,
         S_W1 <> 'REPLAY' & S_W1 <> 'MACRO' & LEFT(S_UP, 1) <> '@' &,
         POS(';', S_UP) = 0 THEN
         CALL HIST_REC RKEY, S_UP
   END
   SELECT
      WHEN RKEY = #PFK03 THEN LEAVING = 1
      WHEN RKEY = #PFK01 THEN CALL SHOWHELP
      WHEN RKEY = #PFK04 THEN DO
         IF STRIP(KPORT) = '' THEN DO
            ERRMSG = 'There is no port in this sector.'
            CALL MACRO_ABORT
         END
         ELSE CALL TRPORT
      END
      WHEN RKEY = #PFK05 THEN DO
         IF STRIP(KPLANET) = '' THEN DO
            ERRMSG = 'There is no planet in this sector.'
            CALL MACRO_ABORT
         END
         ELSE CALL TRPLANET
      END
      WHEN RKEY = #PFK06 THEN CALL SCANNER
      WHEN RKEY = #PFK07 THEN CALL AUTOPILOT ''
      WHEN RKEY = #PFK08 THEN CALL TRBANK
      WHEN RKEY = #PFK09 THEN CALL TRSHIP
      WHEN RKEY = #PFK10 THEN CALL MACROSCREEN
      WHEN RKEY = #PFK11 THEN CALL TRGALAXY ''
      WHEN RKEY = #ENTER THEN CALL CMD
      OTHERWISE NOP
   END
   CALL FSSCLOSE
   RETURN

SHOWHELP:
   ADDRESS FSS
   CALL FSSCLOSE
   CALL FSSINIT
   CALL FSSTITLE 'MVS TRADER - COMMAND & PF-KEY HELP', #PROT
   CALL FSSTEXT 'Movement:  1-9 (numpad) or M <sec>  |  A <sec|r c|bmk> Autopilot', 3, 1, , #PROT + #TURQ
   CALL FSSTEXT 'PF Keys:   PF1:Help  PF3:Quit  PF4:Port  PF5:Planet  PF6:Scanner', 5, 1, , #PROT + #WHITE
   CALL FSSTEXT '           PF7:Auto  PF8:Bank  PF9:Ship  PF10:Macro  PF11:Galaxy', 6, 1, , #PROT + #WHITE
   CALL FSSTEXT 'Commands:  P/PORT, L/LAND, B/BANK, SHIP, GALAXY, CLAIM, NEWS, SCORES', 8, 1, , #PROT + #TURQ
   CALL FSSTEXT '           BMK, PLANETS, TEAM, MAIL, INTEL <sec>, GAMBLE (Sol), SCAN', 9, 1, , #PROT + #TURQ
   CALL FSSTEXT 'Stacking:  Separate steps with ;  (empty ;; = ENTER, PF3-PF10 = PF keys)', 11, 1, , #PROT + #YELLOW
   CALL FSSTEXT '           Ex: 7;P;PF4;PF5;PF3;3;P;PF4;PF5;PF3', 12, 1, , #PROT + #WHITE
   CALL FSSTEXT 'Replay:    REPLAY <n> <reps> replays your last <n> moves/keys.', 14, 1, , #PROT + #YELLOW
   CALL FSSTEXT 'Macros:    Press PF10 (or MACRO) to save/run/grab recent actions.', 15, 1, , #PROT + #YELLOW
   CALL FSSTEXT '           Run saved macro: @<name> <reps>   (e.g. @LOOP1 5)', 16, 1, , #PROT + #WHITE
   CALL FSSTEXT 'Mini-map:  @=Planet  P=Port  $=Lottery  B=BlackHole  *=Owned  .=Empty', 18, 1, , #PROT + #GREEN
   CALL FSSTEXT 'Scanner:   Use line command S, M, or G on any row to move there.', 19, 1, , #PROT + #GREEN
   CALL FSSTEXT '<PFK03> Return', 23, 1, , #PROT + #PINK
   RKEY = FSSREFRESH()
   LEAVING = 0
   CALL FSSCLOSE
   RETURN

AUTOPILOT:
   ARG DEST_ARG
   DEST_ARG = STRIP(DEST_ARG)

   /* If no destination given on command line, prompt for one */
   IF DEST_ARG = '' THEN DO
      ADDRESS FSS
      CALL FSSCLOSE
      CALL FSSINIT
      CALL FSSTITLE 'UNIVERSAL GUIDANCE - AUTOPILOT', #PROT
      CALL FSSTEXT 'Current location: Sector ' || STRIP(CURSEC) || ' (' || STRIP(ROW) || ',' || STRIP(COL) || ')', 4, 3, , #PROT + #YELLOW
      CALL FSSTEXT 'Enter a destination sector (1-' || MAXSECTORS || ') or "row col" (1-' || MAXROWS || '):', 6, 3, , #PROT + #GREEN
      CALL FSSTEXT 'Destination:', 8, 3, , #PROT + #GREEN
      CALL FSSFIELD 'ZDEST', 8, 16, 15, #YELLOW + #USCORE, ''
      CALL FSSCURSOR 'ZDEST'
      CALL FSSTEXT '<ENTER> PLOT COURSE   <PFK03> CANCEL', 23, 3, , #PROT + #WHITE
      DO FOREVER
         RKEY = FSSREFRESH()
         IF RKEY = #PFK03 THEN DO
            CALL FSSCLOSE
            RETURN
         END
         DEST_ARG = STRIP(FSSFGET('ZDEST'))
         IF RKEY = #ENTER & DEST_ARG <> '' THEN LEAVE
         CALL FSSZERRSM 'ENTER SECTOR OR ROW COL'
      END
      CALL FSSCLOSE
   END

   /* Parse "<sector>", "<row> <col>", or "<bookmark_name>" */
   PARSE VALUE DEST_ARG WITH D1 D2 D3
   IF D3 <> '' THEN DO
      ERRMSG = 'Usage: A <sector>  or  A <row> <col>  or  A <bookmark>'
      RETURN
   END
   IF D2 <> '' THEN DO
      IF \DATATYPE(D1, 'W') | \DATATYPE(D2, 'W') | D1 < 1 | D1 > MAXROWS | D2 < 1 | D2 > MAXCOLS THEN DO
         ERRMSG = 'Invalid coordinates. Row and col must be 1 to ' || MAXROWS || '.'
         RETURN
      END
      DESTROW = D1
      DESTCOL = D2
      TOSECTOR = ((DESTROW - 1) * MAXCOLS) + DESTCOL
   END
   ELSE DO
      IF \DATATYPE(D1, 'W') THEN DO
         BSEC = RESOLVE_BMK(D1)
         IF BSEC = '' THEN DO
            ERRMSG = 'Unknown sector or bookmark: ' || D1
            RETURN
         END
         D1 = BSEC
      END
      IF D1 < 1 | D1 > MAXSECTORS THEN DO
         ERRMSG = 'That is uncharted territory.  Autopilot unavailable.'
         RETURN
      END
      TOSECTOR = D1
      DESTROW = TRUNC((TOSECTOR - 1) / MAXCOLS) + 1
      DESTCOL = ((TOSECTOR - 1) // MAXCOLS) + 1
   END

   IF TOSECTOR = STRIP(CURSEC) THEN DO
      ERRMSG = 'You are already in sector ' || TOSECTOR || '.'
      RETURN
   END
   CALL SHIP_STATS STRIP(SHIP)
   AFEE = SH_AFEE
   IF STRIP(MONEY) < AFEE THEN DO
      ERRMSG = 'You need at least ' || AFEE || ' credits to engage autopilot.'
      RETURN
   END

   HOPS = MAX(ABS(DESTROW - STRIP(ROW)), ABS(DESTCOL - STRIP(COL)))

   IF STRIP(AUTOPAY) <> 'Y' THEN DO
      ADDRESS FSS
      CALL FSSCLOSE
      CALL FSSINIT
      CALL FSSTITLE 'AUTOPILOT COURSE PLOT - SECTOR ' || TOSECTOR, #PROT
      CALL FSSTEXT 'FROM: Universal Guidance Navigation System', 3, 2, , #PROT + #TURQ
      CALL FSSTEXT 'Origin:      Sector ' || STRIP(CURSEC) || ' (' || STRIP(ROW) || ',' || STRIP(COL) || ')', 5, 2, , #PROT + #WHITE
      CALL FSSTEXT 'Destination: Sector ' || TOSECTOR || ' (' || DESTROW || ',' || DESTCOL || ')', 6, 2, , #PROT + #YELLOW
      CALL FSSTEXT 'Route:       ' || HOPS || ' sector hops (8-directional trading lanes)', 7, 2, , #PROT + #WHITE
      CALL FSSTEXT 'Guidance Fee: ' || AFEE || ' cr (' || SH_CLASS || ', stops on hazards)', 8, 2, , #PROT + #GREEN
      CALL FSSTEXT 'Respond <Y> to engage, <N> to abort, or <A> to enable autopay.', 10, 2, , #PROT + #TURQ
      CALL FSSTEXT 'CONFIRM:           (Y/n/a)', 12, 2, , #PROT + #GREEN
      CALL FSSFIELD 'ZCONFIRM', 12, 11, 1, #YELLOW + #USCORE, 'Y'
      CALL FSSCURSOR 'ZCONFIRM'
      CALL FSSTEXT '<PFK03> CANCEL   <ENTER> CONFIRM', 23, 2, , #PROT + #WHITE
      GO_FLY = 0
      DO FOREVER
         RKEY = FSSREFRESH()
         IF RKEY = #PFK03 THEN LEAVE
         ACCEPT = STRIP(TRANSLATE(FSSFGET('ZCONFIRM')))
         IF RKEY = #ENTER THEN DO
            IF ACCEPT = 'Y' | ACCEPT = 'A' | ACCEPT = '' THEN DO
               IF ACCEPT = 'A' THEN AUTOPAY = 'Y'
               GO_FLY = 1
            END
            LEAVE
         END
      END
      CALL FSSCLOSE
      IF GO_FLY = 0 THEN RETURN
   END

   CALL FLY_AUTOPILOT TOSECTOR, DESTROW, DESTCOL
   RETURN

FLY_AUTOPILOT:
   /* Step hop-by-hop along shortest 8-way path, stopping on hazards/encounters */
   ARG TARGET_SEC, TARGET_ROW, TARGET_COL
   AROW = STRIP(ROW)
   ACOL = STRIP(COL)
   FLOWN = 0
   FINAL_SEC = STRIP(CURSEC)
   STOPREASON = ''

   SECTORHOLD = SETRECORD('SECTOR')
   ADDRESS TSO
   "VSAMIO OPEN UNISET (READ"
   IF RC <> 0 THEN DO
      ERRMSG = 'Autopilot navigation database unavailable.'
      ADDRESS FSS
      RETURN
   END

   /* Pre-scan active player sectors once for O(1) encounter checks per hop */
   ENEMY_SECTS = ''
   "VSAMIO LOCATE UNISET (KEY PLY"
   IF RC = 0 THEN DO FOREVER
      THISPLY = ''
      "VSAMIO READ UNISET (NEXT VAR THISPLY"
      IF RC <> 0 | LEFT(THISPLY, 3) <> 'PLY' THEN LEAVE
      CALL SPLITRECORD 'PLWORK', THISPLY
      IF STRIP(WPLRKEY) <> STRIP(PLRKEY) & STRIP(WFIGHTERS) > 0 THEN
         ENEMY_SECTS = ENEMY_SECTS || ' ' || STRIP(WCURSEC)
   END

   /* Traverse sector by sector */
   DO WHILE AROW <> TARGET_ROW | ACOL <> TARGET_COL
      IF AROW < TARGET_ROW THEN AROW = AROW + 1
      ELSE IF AROW > TARGET_ROW THEN AROW = AROW - 1
      IF ACOL < TARGET_COL THEN ACOL = ACOL + 1
      ELSE IF ACOL > TARGET_COL THEN ACOL = ACOL - 1

      NEXTSEC = ((AROW - 1) * MAXCOLS) + ACOL
      FLOWN = FLOWN + 1
      FINAL_SEC = NEXTSEC

      SEKEY = FIXKEY('SEC' || NEXTSEC)
      SECREC = ''
      "VSAMIO READ UNISET (KEY " || SEKEY || " VAR SECREC"
      IF RC = 0 THEN DO
         CALL SPLITRECORD 'SECTOR', SECREC
         IF WORDPOS(NEXTSEC, ENEMY_SECTS) > 0 THEN DO
            STOPREASON = 'SHIP DETECTED IN SECTOR ' || NEXTSEC
            LEAVE
         END
         IF STRIP(BLACKHOLE) <> '' THEN DO
            STOPREASON = 'BLACK HOLE IN SECTOR ' || NEXTSEC
            LEAVE
         END
         IF STRIP(LOTTERY) <> '' THEN DO
            STOPREASON = 'LOTTERY BEACON IN SECTOR ' || NEXTSEC
            LEAVE
         END
      END
   END
   "VSAMIO CLOSE UNISET"
   CALL SPLITRECORD 'SECTOR', SECTORHOLD
   ADDRESS FSS

   MONEY = STRIP(MONEY) - AFEE
   CURSEC = FINAL_SEC
   CALL UPDATEUSER

   IF STOPREASON = '' THEN
      ERRMSG = 'Autopilot arrived at sector ' || FINAL_SEC || ' (' || FLOWN || ' hops).'
   ELSE
      ERRMSG = 'Autopilot disengaged after ' || FLOWN || ' hops: ' || STOPREASON || '.'
   RETURN

CMD:
   MYCMD = STRIP(TRANSLATE(MYCMD))
   IF MYCMD = '' THEN RETURN

   /* Stacked commands separated by ';' (e.g. 7;P;PF4;PF5;PF3 or 7;P;2;;) */
   IF POS(';', MYCMD) > 0 THEN DO
      CALL MACRO_PUSH MYCMD, 1
      RETURN
   END

   /* Shorthand '@name <reps>' to run a saved macro */
   IF LEFT(MYCMD, 1) = '@' THEN DO
      PARSE VALUE SUBSTR(MYCMD, 2) WITH MNAME MREPS
      CALL MACRO_RUN MNAME, MREPS
      RETURN
   END

   SELECT
      WHEN MYCMD = '1' THEN MYCMD = 'M ' || STRIP(GETROWCOL(ROW + 1, COL - 1))
      WHEN MYCMD = '2' THEN MYCMD = 'M ' || STRIP(GETROWCOL(ROW + 1, COL))
      WHEN MYCMD = '3' THEN MYCMD = 'M ' || STRIP(GETROWCOL(ROW + 1, COL + 1))
      WHEN MYCMD = '4' THEN MYCMD = 'M ' || STRIP(GETROWCOL(ROW, COL - 1))
      WHEN MYCMD = '6' THEN MYCMD = 'M ' || STRIP(GETROWCOL(ROW, COL + 1))
      WHEN MYCMD = '7' THEN MYCMD = 'M ' || STRIP(GETROWCOL(ROW - 1, COL - 1))
      WHEN MYCMD = '8' THEN MYCMD = 'M ' || STRIP(GETROWCOL(ROW - 1, COL))
      WHEN MYCMD = '9' THEN MYCMD = 'M ' || STRIP(GETROWCOL(ROW - 1, COL + 1))
      OTHERWISE NOP
   END

   PARSE VALUE MYCMD WITH COMM OPT
   SELECT
      WHEN COMM = 'MACRO' THEN CALL MACRO_CMD OPT
      WHEN COMM = 'REPLAY' THEN CALL HIST_REPLAY OPT
      WHEN COMM = 'BANK' | COMM = 'B' THEN CALL TRBANK
      WHEN COMM = 'SHIP' THEN CALL TRSHIP
      WHEN COMM = 'GALAXY' | COMM = 'GAL' THEN CALL TRGALAXY ''
      WHEN COMM = 'NEWS' THEN CALL TRGALAXY 'NEWS'
      WHEN COMM = 'SCORES' | COMM = 'TOP' THEN CALL TRGALAXY 'SCORES'
      WHEN COMM = 'BMK' | COMM = 'BOOKMARK' THEN CALL TRGALAXY 'BMK'
      WHEN COMM = 'PLANETS' THEN CALL TRGALAXY 'PLANETS'
      WHEN COMM = 'TEAM' | COMM = 'CORP' THEN CALL TRGALAXY 'TEAM'
      WHEN COMM = 'MAIL' | COMM = 'COMMS' THEN CALL TRGALAXY 'MAIL'
      WHEN COMM = 'INTEL' THEN CALL TRGALAXY 'INTEL ' || OPT
      WHEN COMM = 'GAMBLE' | COMM = 'CASINO' THEN DO
         IF STRIP(CURSEC) = 5 THEN CALL TRPORT 'GAMBLE'
         ELSE ERRMSG = 'Harry Mudd only runs his casino at Sol Starport (Sector 5).'
      END
      WHEN COMM = 'SHIPNAME' THEN CALL CHANGESHIPNAME
      WHEN COMM = 'CLAIM' THEN CALL MAKECLAIM
      WHEN COMM = 'SCAN' | COMM = 'S' THEN CALL SCANNER
      WHEN LEFT(COMM, 1) = 'M' THEN CALL MOVEMENT OPT
      WHEN LEFT(COMM, 1) = 'A' THEN CALL AUTOPILOT OPT
      WHEN LEFT(COMM, 1) = 'L' THEN DO
         IF STRIP(KPLANET) = '' THEN DO
            ERRMSG = 'There is no planet in this sector.'
            CALL MACRO_ABORT
         END
         ELSE
            CALL TRPLANET
      END
      WHEN LEFT(COMM, 1) = 'P' | LEFT(COMM, 1) = 'T' THEN DO
         IF STRIP(KPORT) = '' THEN DO
            ERRMSG = 'There is no port in this sector.'
            CALL MACRO_ABORT
         END
         ELSE
            CALL TRPORT
      END
      OTHERWISE DO
         ERRMSG = 'Unknown command: ' || COMM || ' (Press PF1 for help)'
         CALL MACRO_ABORT
      END
   END
   RETURN

MOVEMENT:
   ARG TOSECT
   TOSECT = STRIP(TOSECT)
   IF \DATATYPE(TOSECT, 'W') | TOSECT < 1 | TOSECT > MAXSECTORS THEN DO
      ERRMSG = 'That would move you into uncharted space.'
      RETURN
   END
   IF WORDPOS(TOSECT, GETEXITS()) = 0 THEN DO
      ERRMSG = "You can't get there from here.  Try again."
      RETURN
   END
   CURSEC = TOSECT
   CALL UPDATEUSER
   RETURN

SMSCAN:
   /* Builds 3x3 mini-scanner using a single VSAM OPEN/CLOSE */
   DROP SSCAN. SSEC. SRPT.
   THISROW = STRIP(ROW)
   THISCOL = STRIP(COL)
   SSCAN.1 = ':-----:-----:-----.'
   SSCAN.2 = ':     :     :     :'
   SSCAN.3 = SSCAN.1
   SSCAN.4 = SSCAN.2
   SSCAN.5 = SSCAN.1
   SSCAN.6 = SSCAN.2
   SSCAN.7 = SSCAN.1
   SSCAN.0 = 7

   SSEC.1 = STRIP(GETROWCOL(THISROW - 1, THISCOL - 1))
   SSEC.2 = STRIP(GETROWCOL(THISROW - 1, THISCOL))
   SSEC.3 = STRIP(GETROWCOL(THISROW - 1, THISCOL + 1))
   SSEC.4 = STRIP(GETROWCOL(THISROW, THISCOL - 1))
   SSEC.5 = STRIP(GETROWCOL(THISROW, THISCOL))
   SSEC.6 = STRIP(GETROWCOL(THISROW, THISCOL + 1))
   SSEC.7 = STRIP(GETROWCOL(THISROW + 1, THISCOL - 1))
   SSEC.8 = STRIP(GETROWCOL(THISROW + 1, THISCOL))
   SSEC.9 = STRIP(GETROWCOL(THISROW + 1, THISCOL + 1))

   SECTORHOLD = SETRECORD('SECTOR')
   ADDRESS TSO
   "VSAMIO OPEN UNISET (READ"
   DO I = 1 TO 9
      IF I = 5 THEN DO
         SRPT.I = '***'
         ITERATE
      END
      IF SSEC.I = 0 THEN DO
         SRPT.I = 'XXX'
         ITERATE
      END
      SEKEY = FIXKEY('SEC' || SSEC.I)
      SECREC = ''
      "VSAMIO READ UNISET (KEY " || SEKEY || " VAR SECREC"
      IF RC <> 0 THEN DO
         SRPT.I = '???'
         ITERATE
      END
      CALL SPLITRECORD 'SECTOR', SECREC
      ICO = ''
      IF STRIP(BLACKHOLE) <> '' THEN ICO = ICO || 'B'
      IF STRIP(LOTTERY) <> '' THEN ICO = ICO || '$'
      IF STRIP(KPLANET) <> '' THEN ICO = ICO || '@'
      IF STRIP(KPORT) <> '' THEN ICO = ICO || 'P'
      IF STRIP(OWNER) <> '' & STRIP(OWNER) <> '0' THEN ICO = ICO || '*'
      IF ICO = '' THEN ICO = ' . '
      ELSE ICO = CENTER(LEFT(ICO, 3), 3)
      SRPT.I = ICO
   END
   "VSAMIO CLOSE UNISET"
   ADDRESS FSS

   SSCAN.2 = OVERLAY(SRPT.1, SSCAN.2, 3)
   SSCAN.2 = OVERLAY(SRPT.2, SSCAN.2, 9)
   SSCAN.2 = OVERLAY(SRPT.3, SSCAN.2, 15)
   SSCAN.4 = OVERLAY(SRPT.4, SSCAN.4, 3)
   SSCAN.4 = OVERLAY(SRPT.5, SSCAN.4, 9)
   SSCAN.4 = OVERLAY(SRPT.6, SSCAN.4, 15)
   SSCAN.6 = OVERLAY(SRPT.7, SSCAN.6, 3)
   SSCAN.6 = OVERLAY(SRPT.8, SSCAN.6, 9)
   SSCAN.6 = OVERLAY(SRPT.9, SSCAN.6, 15)

   /* Restore current sector */
   CALL SPLITRECORD 'SECTOR', SECTORHOLD
   RETURN

SCANNER:
   OFFS = DCL('$DEFINE', 'LRSCAN')
   OFFS = DCL('LSECTOR', 1, 9, 'CHAR')
   OFFS = DCL('LPORT', , 20, 'CHAR')
   OFFS = DCL('LPLAN', , 20, 'CHAR')
   OFFS = DCL('LDEF', , 15, 'CHAR')
   OFFS = DCL('LANOM', , 15, 'CHAR')
   LSECTOR = 'SECTOR'
   LPORT = 'PORT'
   LPLAN = 'PLANET'
   LDEF = 'DEFENSE'
   LANOM = 'ANOMALIES'
   HEADER = SETRECORD('LRSCAN')

   DROP EXITS. BUFFER.
   BUFFER.0 = 0
   CALL SPLIT GETEXITS(), 'EXITS.'
   IF EXITS.0 = 0 THEN DO
      ERRMSG = 'Interference has rendered sensors inoperable.'
      RETURN
   END

   /* Save current sector/planet/port ONCE before scanning neighbors */
   SECTORHOLD = SETRECORD('SECTOR')
   PLANETHOLD = SETRECORD('PLANET')
   PORTHOLD = SETRECORD('PORT')

   ADDRESS TSO
   "VSAMIO OPEN UNISET (READ"
   DO I = 1 TO EXITS.0
      THISID = STRIP(EXITS.I)
      SEKEY = FIXKEY('SEC' || THISID)
      SECREC = ''
      "VSAMIO READ UNISET (KEY " || SEKEY || " VAR SECREC"
      IF RC <> 0 THEN ITERATE
      CALL SPLITRECORD 'SECTOR', SECREC

      LSECTOR = STRIP(SECTID)
      LPORT = 'None'
      LPLAN = 'None'
      IF STRIP(KPORT) <> '' THEN DO
         PRECRD = ''
         "VSAMIO READ UNISET (KEY " || STRIP(KPORT) || " VAR PRECRD"
         IF RC = 0 THEN DO
            CALL SPLITRECORD 'PORT', PRECRD
            IF STRIP(TNAME) <> '' THEN LPORT = STRIP(TNAME)
         END
      END
      IF STRIP(KPLANET) <> '' THEN DO
         PLRECD = ''
         "VSAMIO READ UNISET (KEY " || STRIP(KPLANET) || " VAR PLRECD"
         IF RC = 0 THEN DO
            CALL SPLITRECORD 'PLANET', PLRECD
            IF STRIP(PNAME) <> '' THEN LPLAN = STRIP(PNAME)
         END
      END

      LDEF = 'Unknown'
      LANOM = ''
      IF STRIP(OWNER) = '0' THEN OWNER = ''
      IF STRIP(BLACKHOLE) <> '' THEN LANOM = 'BLACKHOLE '
      IF STRIP(LOTTERY) <> '' THEN LANOM = LANOM || 'LOTTERY '
      IF STRIP(OWNER) <> '' THEN LANOM = LANOM || 'OWNED(' || STRIP(OWNER) || ')'

      BUFCOUNT = BUFFER.0 + 1
      BUFFER.BUFCOUNT = SETRECORD('LRSCAN')
      BUFFER.0 = BUFCOUNT
   END
   "VSAMIO CLOSE UNISET"

   /* Restore current sector/planet/port */
   CALL SPLITRECORD 'SECTOR', SECTORHOLD
   CALL SPLITRECORD 'PLANET', PLANETHOLD
   CALL SPLITRECORD 'PORT', PORTHOLD

   CALL SETG 'SCAN_DEST', ''
   ADDRESS FSS
   CALL FSSCLOSE
   CALL FSSINIT
   _screen.footer = 'Line cmds: S/M/G=Move to sector   PFK03=EXIT'
   _screen.color.List2 = #YELLOW
   _screen.color.Top2 = #WHITE
   CALL FMTLIST 1, '_', HEADER, , 'Scanner'
   SCANDEST = STRIP(GETG('SCAN_DEST'))
   IF SCANDEST <> '' THEN DO
      CALL SETG 'SCAN_DEST', ''
      CALL MOVEMENT SCANDEST
   END
   RETURN

SCANNER_S:
SCANNER_M:
SCANNER_G:
   CALL SETG 'SCAN_DEST', WORD(ARG(1), 1)
   RETURN 4

WRITEUSER:
   /* Create a new player record */
   PLKEY = FIXKEY('PLY' || UID)
   PLRKEY = PLKEY
   USERID = UID
   TEAM = 0
   SCORE = 0
   HANDLE = PlayerName
   SHIP = 0
   SHIP_NAME = ShipName
   HOLDS = 100
   FOOD = 0
   EQUIP = 0
   MATL = 0
   MONEY = 50000
   FIGHTERS = 10000
   MINES = 0
   GENDEV = 0
   NUKES = 0
   BOOTS = 0
   MODERATED = 'N'
   SUSPEND = 'N'
   CURSEC = PICKSECTOR()
   AUTOPAY = 'N'
   WELC = 'Y'
   ARMOR = 50
   CURRENT = LEFT(SETRECORD('PLAYER'), 256)

   ADDRESS TSO
   "VSAMIO OPEN UNISET (UPDATE"
   "VSAMIO WRITE UNISET (KEY " || PLKEY || " VAR CURRENT"
   WRC = RC
   WRCX = RCX
   "VSAMIO CLOSE UNISET"
   IF WRC <> 0 THEN DO
      SAY 'UNABLE TO WRITE PLAYER RECORD RC=' || WRC || ', RCX=' || WRCX
      CALL ENDPROG
   END
   NEWUSER = 0
   RETURN

UPDATEUSER:
   ADDRESS TSO
   PLKEY = FIXKEY('PLY' || UID)
   CURRENT = LEFT(SETRECORD('PLAYER'), 256)
   "VSAMIO OPEN UNISET (UPDATE"
   "VSAMIO READ UNISET (KEY " || PLKEY || " UPDATE VAR OLDREC"
   "VSAMIO WRITE UNISET (KEY " || PLKEY || " VAR CURRENT"
   WRC = RC
   WRCX = RCX
   "VSAMIO CLOSE UNISET"
   IF WRC <> 0 THEN
      ERRMSG = 'UNABLE TO UPDATE PLAYER RECORD RC=' || WRC || ', RCX=' || WRCX
   RETURN

READUSER:
   PLKEY = FIXKEY('PLY' || UID)
   NEWUSER = 1
   CURRENT = ''
   ADDRESS TSO
   "VSAMIO OPEN UNISET (READ"
   "VSAMIO READ UNISET (KEY " || PLKEY || " VAR CURRENT"
   RRC = RC
   "VSAMIO CLOSE UNISET"
   IF RRC = 0 & LEFT(CURRENT, 20) = PLKEY THEN DO
      CALL SPLITRECORD 'PLAYER', CURRENT
      IF STRIP(USERID) = STRIP(UID) THEN DO
         PlayerName = STRIP(HANDLE)
         ShipName = STRIP(SHIP_NAME)
         IF STRIP(CURSEC) = '' | \DATATYPE(STRIP(CURSEC), 'W') THEN DO
            CURSEC = PICKSECTOR()
            CALL UPDATEUSER
         END
         IF STRIP(ARMOR) = '' | \DATATYPE(STRIP(ARMOR), 'W') THEN ARMOR = 0
         NEWUSER = 0
      END
   END
   RETURN

ENDPROG:
   ADDRESS FSS
   CALL FSSCLOSE
   CALL CLOSEDSN
   EXIT 0

OPENDSN:
   ADDRESS TSO
   "ALLOC FILE(UNISET) DSN('TRADER.UNIVERSE') SHR"
   IF RC <> 0 THEN DO
      SAY 'UNABLE TO ACCESS THE UNIVERSE DATASET (TRADER.UNIVERSE).'
      EXIT 8
   END
   RETURN

CLOSEDSN:
   ADDRESS TSO
   "FREE FILE(UNISET)"
   RETURN

FIXKEY:
   ARG INKEY
   INKEY = SUBSTR(INKEY, 1, 20, '_')
   RETURN TRANSLATE(INKEY, '_', ' ')

PICKSECTOR:
   RNDROW = RANDOM(1, MAXROWS)
   RNDCOL = RANDOM(1, MAXCOLS)
   RETURN ((RNDROW - 1) * MAXCOLS) + RNDCOL

GETROWCOL:
   ARG R, C
   IF R < 1 | R > MAXROWS | C < 1 | C > MAXCOLS THEN RETURN '0 '
   RETURN (((R - 1) * MAXCOLS) + C) || ' '

GETEXITS:
   MYROW = STRIP(ROW)
   MYCOL = STRIP(COL)
   TOSECTS = ''
   TOSECTS = TOSECTS || STRIP(GETROWCOL(MYROW - 1, MYCOL - 1)) || ' '
   TOSECTS = TOSECTS || STRIP(GETROWCOL(MYROW - 1, MYCOL)) || ' '
   TOSECTS = TOSECTS || STRIP(GETROWCOL(MYROW - 1, MYCOL + 1)) || ' '
   TOSECTS = TOSECTS || STRIP(GETROWCOL(MYROW, MYCOL - 1)) || ' '
   TOSECTS = TOSECTS || STRIP(GETROWCOL(MYROW, MYCOL + 1)) || ' '
   TOSECTS = TOSECTS || STRIP(GETROWCOL(MYROW + 1, MYCOL - 1)) || ' '
   TOSECTS = TOSECTS || STRIP(GETROWCOL(MYROW + 1, MYCOL)) || ' '
   TOSECTS = TOSECTS || STRIP(GETROWCOL(MYROW + 1, MYCOL + 1)) || ' '
   DO FOREVER
      THISWORD = WORDPOS('0', TOSECTS)
      IF THISWORD = 0 THEN LEAVE
      TOSECTS = DELWORD(TOSECTS, THISWORD, 1)
   END
   RETURN STRIP(TOSECTS)

READSECTOR:
   ARG SECT
   SECT = STRIP(SECT)
   IF SECT = '' | SECT = 0 THEN RETURN
   SEKEY = FIXKEY('SEC' || SECT)
   SECREC = ''
   CALL SPLITRECORD 'PORT', ''
   CALL SPLITRECORD 'PLANET', ''
   ADDRESS TSO
   "VSAMIO OPEN UNISET (READ"
   "VSAMIO READ UNISET (KEY " || SEKEY || " VAR SECREC"
   RRC = RC
   IF RRC = 0 THEN DO
      CALL SPLITRECORD 'SECTOR', SECREC
      IF STRIP(KPORT) <> '' THEN DO
         PRECRD = ''
         "VSAMIO READ UNISET (KEY " || STRIP(KPORT) || " VAR PRECRD"
         IF RC = 0 & LEFT(PRECRD, 20) = STRIP(KPORT) THEN
            CALL SPLITRECORD 'PORT', PRECRD
      END
      IF STRIP(KPLANET) <> '' THEN DO
         PLRECD = ''
         "VSAMIO READ UNISET (KEY " || STRIP(KPLANET) || " VAR PLRECD"
         IF RC = 0 & LEFT(PLRECD, 20) = STRIP(KPLANET) THEN
            CALL SPLITRECORD 'PLANET', PLRECD
      END
   END
   "VSAMIO CLOSE UNISET"
   IF STRIP(TNAME) = '' THEN TNAME = 'NO PORT'
   IF STRIP(PNAME) = '' THEN PNAME = 'No planet'
   ADDRESS FSS
   RETURN

WRITESECTOR:
   SEKEY = FIXKEY('SEC' || STRIP(SECTID))
   SECREC = LEFT(SETRECORD('SECTOR'), 256)
   ADDRESS TSO
   "VSAMIO OPEN UNISET (UPDATE"
   "VSAMIO READ UNISET (KEY " || SEKEY || " UPDATE VAR DUMMYREC"
   "VSAMIO WRITE UNISET (KEY " || SEKEY || " VAR SECREC"
   WRC = RC
   WRCX = RCX
   "VSAMIO CLOSE UNISET"
   IF WRC <> 0 THEN DO
      SAY 'UNABLE TO UPDATE SECTOR (' || SEKEY || ') RC=' || WRC || ' RCX=' || WRCX
      CALL ENDPROG
   END
   ADDRESS FSS
   RETURN

READPLANET:
   ARG PLANETKEY
   PLANETKEY = STRIP(PLANETKEY)
   READREC = ''
   ADDRESS TSO
   "VSAMIO OPEN UNISET (READ"
   "VSAMIO READ UNISET (KEY " || PLANETKEY || " VAR READREC"
   RRC = RC
   "VSAMIO CLOSE UNISET"
   IF RRC = 0 & LEFT(READREC, 20) = PLANETKEY THEN
      CALL SPLITRECORD 'PLANET', READREC
   ELSE
      CALL SPLITRECORD 'PLANET', ''
   ADDRESS FSS
   RETURN

UPDATEPLANET:
   PLKEY = STRIP(PLAKEY)
   PLRECORD = LEFT(SETRECORD('PLANET'), 256)
   ADDRESS TSO
   "VSAMIO OPEN UNISET (UPDATE"
   "VSAMIO READ UNISET (KEY " || PLKEY || " UPDATE VAR DUMMYREC"
   "VSAMIO WRITE UNISET (KEY " || PLKEY || " VAR PLRECORD"
   "VSAMIO CLOSE UNISET"
   ADDRESS FSS
   RETURN

READPORT:
   ARG PORTKEY
   PORTKEY = STRIP(PORTKEY)
   READREC = ''
   ADDRESS TSO
   "VSAMIO OPEN UNISET (READ"
   "VSAMIO READ UNISET (KEY " || PORTKEY || " VAR READREC"
   RRC = RC
   "VSAMIO CLOSE UNISET"
   IF RRC = 0 & LEFT(READREC, 20) = PORTKEY THEN
      CALL SPLITRECORD 'PORT', READREC
   ELSE
      CALL SPLITRECORD 'PORT', ''
   ADDRESS FSS
   RETURN

UPDATEPORT:
   PRKEY = STRIP(PORKEY)
   PRRECORD = LEFT(SETRECORD('PORT'), 256)
   ADDRESS TSO
   "VSAMIO OPEN UNISET (UPDATE"
   "VSAMIO READ UNISET (KEY " || PRKEY || " UPDATE VAR DUMMYREC"
   "VSAMIO WRITE UNISET (KEY " || PRKEY || " VAR PRRECORD"
   "VSAMIO CLOSE UNISET"
   ADDRESS FSS
   RETURN

PORTMARKET:
   PORTLINE1 = ''
   PORTLINE2 = ''
   PORTLINE3 = ''
   SELLING_FOOD = 1
   SELLING_EQUIP = 0
   SELLING_MATL = 0
   IF STRIP(TEQUIP) > STRIP(TFOOD) THEN DO
      SELLING_FOOD = 0
      SELLING_EQUIP = 1
   END
   IF STRIP(TMATL) > STRIP(TFOOD) & STRIP(TMATL) > STRIP(TEQUIP) THEN DO
      SELLING_MATL = 1
      SELLING_FOOD = 0
      SELLING_EQUIP = 0
   END
   IF SELLING_FOOD = 1 THEN
      PORTLINE1 = '     Food:  ' || STRIP(TFOOD) || ' (Selling)'
   ELSE
      PORTLINE1 = '     Food:  ' || STRIP(TFOOD) || ' (Buying)'
   IF SELLING_EQUIP = 1 THEN
      PORTLINE2 = 'Equipment:  ' || STRIP(TEQUIP) || ' (Selling)'
   ELSE
      PORTLINE2 = 'Equipment:  ' || STRIP(TEQUIP) || ' (Buying)'
   IF SELLING_MATL = 1 THEN
      PORTLINE3 = ' Material:  ' || STRIP(TMATL) || ' (Selling)'
   ELSE
      PORTLINE3 = ' Material:  ' || STRIP(TMATL) || ' (Buying)'
   RETURN

MAKECLAIM:
   ADDRESS FSS
   CALL FSSCLOSE
   CALL FSSINIT
   CALL FSSTITLE 'CLAIM THIS SYSTEM', #PROT
   CALL FSSTEXT 'You are about to claim this system as your own.', 4, 1, , #PROT + #GREEN
   CALL FSSTEXT 'If a sector is already claimed by somebody else, you cannot', 6, 1, , #PROT + #GREEN
   CALL FSSTEXT 'claim it yourself.  Unclaimed sectors in this system will', 7, 1, , #PROT + #GREEN
   CALL FSSTEXT 'be registered to you.', 8, 1, , #PROT + #GREEN
   CALL FSSTEXT 'What are you going to name this system?', 10, 1, , #PROT + #GREEN
   CALL FSSFIELD 'ZSYSNAME', 10, 41, 30, #YELLOW + #USCORE, ''
   CALL FSSCURSOR 'ZSYSNAME'
   CALL FSSTEXT '<PFK03> CANCEL  <ENTER> Register claim', 24, 1, , #PROT + #WHITE
   DO FOREVER
      RKEY = FSSREFRESH()
      IF RKEY = #PFK03 THEN LEAVE
      NEWSYSNAME = STRIP(FSSFGET('ZSYSNAME'))
      IF NEWSYSNAME = '' THEN DO
         CALL FSSZERRSM 'PROVIDE A NAME'
         ITERATE
      END
      IF RKEY = #ENTER THEN DO
         CALL CLAIMSYSTEM
         LEAVE
      END
   END
   CALL FSSCLOSE
   RETURN

CLAIMSYSTEM:
   /* Claims current sector and all adjacent unclaimed sectors in one OPEN */
   DROP EXITS.
   CALL SPLIT GETEXITS(), 'EXITS.'
   EXCOUNT = EXITS.0 + 1
   EXITS.EXCOUNT = STRIP(SECTID)
   EXITS.0 = EXCOUNT

   SECTORHOLD = SETRECORD('SECTOR')
   ADDRESS TSO
   "VSAMIO OPEN UNISET (UPDATE"
   DO I = 1 TO EXITS.0
      IF IS_SAFEZONE(EXITS.I) THEN DO
         ERRMSG = 'Federation Space (Sol) cannot be claimed.'
         ITERATE
      END
      SEKEY = FIXKEY('SEC' || STRIP(EXITS.I))
      SECREC = ''
      "VSAMIO READ UNISET (KEY " || SEKEY || " UPDATE VAR SECREC"
      IF RC <> 0 THEN ITERATE
      CALL SPLITRECORD 'SECTOR', SECREC
      IF SUBSTR(OWNER, 1, 3) = 'PLY' | STRIP(OWNER) = '0' THEN OWNER = ''
      IF STRIP(OWNER) <> '' & STRIP(OWNER) <> STRIP(UID) THEN DO
         ERRMSG = 'Unable to register some or all of your claims.'
         ITERATE
      END
      OWNER = UID
      SYSNAME = NEWSYSNAME
      SECREC = LEFT(SETRECORD('SECTOR'), 256)
      "VSAMIO WRITE UNISET (KEY " || SEKEY || " VAR SECREC"
   END
   "VSAMIO CLOSE UNISET"
   ADDRESS FSS

   CALL SPLITRECORD 'SECTOR', SECTORHOLD
   CURSEC = STRIP(SECTID)
   RETURN

RIGHTADJ:
   ARG val, len
   val = STRIP(val)
   IF LENGTH(val) >= len THEN RETURN val
   RETURN RIGHT(val, len)

IS_SAFEZONE:
   /* Federation Safe Zone: Sectors 1-10 & immediate surrounds (R<=2, C<=11) */
   ARG SZ_SEC
   SZ_SEC = STRIP(SZ_SEC)
   IF \DATATYPE(SZ_SEC, 'W') | SZ_SEC < 1 THEN RETURN 0
   SZ_R = TRUNC((SZ_SEC - 1) / MAXCOLS) + 1
   SZ_C = ((SZ_SEC - 1) // MAXCOLS) + 1
   RETURN (SZ_R <= 2 & SZ_C <= 11)

SHIP_STATS:
   /* Sets SH_CLASS, SH_MAXH, SH_MAXF, SH_AFEE, SH_MAXA for ship hull 0..4 */
   ARG HULLNO
   SELECT
      WHEN HULLNO = '1' THEN DO
         SH_CLASS = 'Scout Courier' ; SH_MAXH = 300 ; SH_MAXF = 20000 ; SH_AFEE = 15 ; SH_MAXA = 100
      END
      WHEN HULLNO = '2' THEN DO
         SH_CLASS = 'Merchant Freighter' ; SH_MAXH = 1500 ; SH_MAXF = 25000 ; SH_AFEE = 40 ; SH_MAXA = 200
      END
      WHEN HULLNO = '3' THEN DO
         SH_CLASS = 'Strike Corvette' ; SH_MAXH = 600 ; SH_MAXF = 75000 ; SH_AFEE = 35 ; SH_MAXA = 350
      END
      WHEN HULLNO = '4' THEN DO
         SH_CLASS = 'Imperial Dreadnought' ; SH_MAXH = 1000 ; SH_MAXF = 250000 ; SH_AFEE = 75 ; SH_MAXA = 500
      END
      OTHERWISE DO
         SH_CLASS = 'Starter Shuttle' ; SH_MAXH = 250 ; SH_MAXF = 15000 ; SH_AFEE = 50 ; SH_MAXA = 50
      END
   END
   RETURN

SEND_MAIL:
   PARSE ARG M_TO, M_TXT
   M_TO = LEFT(STRIP(TRANSLATE(M_TO)), 8)
   IF M_TO = '' | LEFT(M_TO, 3) = 'NPC' | M_TO = 'FED' | M_TO = 'CABAL' | M_TO = 'ROGUE' THEN RETURN
   M_SEQ = TRANSLATE(TIME(), '', ':') || RIGHT(RANDOM(0, 99), 2, '0')
   M_KEY = FIXKEY('MSG' || M_TO || '_' || M_SEQ)
   M_REC = LEFT(M_KEY || LEFT(TIME(), 5) || ' ' || M_TXT, 256)
   ADDRESS TSO
   "VSAMIO OPEN UNISET (UPDATE"
   IF RC = 0 THEN DO
      "VSAMIO WRITE UNISET (KEY " || M_KEY || " VAR M_REC"
      "VSAMIO CLOSE UNISET"
   END
   ADDRESS FSS
   RETURN

CHECK_MAIL:
   MPREF = TRANSLATE('MSG' || LEFT(STRIP(UID), 8) || '_', '_', ' ')
   DROP MKEYS. MTEXTS.
   MKEYS.0 = 0
   ADDRESS TSO
   "VSAMIO OPEN UNISET (READ"
   IF RC = 0 THEN DO
      "VSAMIO LOCATE UNISET (KEY " || MPREF
      IF RC = 0 THEN DO FOREVER
         MREC = ''
         "VSAMIO READ UNISET (NEXT VAR MREC"
         IF RC <> 0 | LEFT(MREC, LENGTH(MPREF)) <> MPREF THEN LEAVE
         MC = MKEYS.0 + 1
         MKEYS.MC = LEFT(MREC, 20)
         MTEXTS.MC = STRIP(SUBSTR(MREC, 21))
         MKEYS.0 = MC
         IF MC >= 16 THEN LEAVE
      END
      "VSAMIO CLOSE UNISET"
   END
   IF MKEYS.0 = 0 THEN DO ; ADDRESS FSS ; RETURN ; END

   ADDRESS FSS
   CALL FSSCLOSE
   CALL FSSINIT
   CALL FSSTITLE 'SUBSPACE MAILBOX - INCOMING TRANSMISSIONS (' || MKEYS.0 || ')', #PROT + #YELLOW
   CALL FSSTEXT 'The following happened since your last session:', 3, 3, , #PROT + #TURQ
   DO MI = 1 TO MKEYS.0
      CALL FSSTEXT LEFT(MTEXTS.MI, 74), 4 + MI, 3, , #PROT + #WHITE
   END
   CALL FSSTEXT '<PFK03> Clear mailbox and continue', 23, 3, , #PROT + #PINK
   CALL FSSREFRESH()
   CALL FSSCLOSE

   ADDRESS TSO
   "VSAMIO OPEN UNISET (UPDATE"
   IF RC = 0 THEN DO
      DO MI = 1 TO MKEYS.0
         "VSAMIO DELETE UNISET (KEY " || MKEYS.MI
      END
      "VSAMIO CLOSE UNISET"
   END
   ADDRESS FSS
   RETURN

ADDNEWS:
   PARSE ARG NTEXT
   NSEQ = DATE('S') || TRANSLATE(TIME(), '', ':') || RIGHT(RANDOM(0, 99), 2, '0')
   NKEY = FIXKEY('NWS' || NSEQ)
   NREC = LEFT(NKEY || LEFT(TIME(), 5) || ' ' || NTEXT, 256)
   ADDRESS TSO
   "VSAMIO OPEN UNISET (UPDATE"
   IF RC = 0 THEN DO
      "VSAMIO WRITE UNISET (KEY " || NKEY || " VAR NREC"
      "VSAMIO CLOSE UNISET"
   END
   ADDRESS FSS
   RETURN

RESOLVE_BMK:
   ARG BNAME
   BNAME = LEFT(STRIP(TRANSLATE(BNAME)), 8)
   BKEY = FIXKEY('BMK' || LEFT(STRIP(UID), 8) || '_' || BNAME)
   BREC = ''
   ADDRESS TSO
   "VSAMIO OPEN UNISET (READ"
   IF RC <> 0 THEN DO ; ADDRESS FSS ; RETURN '' ; END
   "VSAMIO READ UNISET (KEY " || BKEY || " VAR BREC"
   RRC = RC
   "VSAMIO CLOSE UNISET"
   ADDRESS FSS
   IF RRC = 0 & LEFT(BREC, 20) = BKEY THEN
      RETURN WORD(STRIP(SUBSTR(BREC, 21)), 1)
   RETURN ''

MOD4_PANEL:
   /* Extra live Galactic News & Bookmarks dashboard on 43x80 terminals */
   CALL SHIP_STATS STRIP(SHIP)
   CALL FSSTEXT COPIES('-', 79), 25, 1, , #PROT + #BLUE
   CALL FSSTEXT 'GALACTIC NEWS FEED', 26, 1, , #PROT + #YELLOW
   CALL FSSTEXT 'Hull: ' || SH_CLASS || '  Team: ' || STRIP(TEAM), 26, 44, , #PROT + #TURQ
   DROP M4N. M4B.
   M4N.0 = 0 ; M4B.0 = 0
   BMKPREF = TRANSLATE('BMK' || LEFT(STRIP(UID), 8) || '_', '_', ' ')
   ADDRESS TSO
   "VSAMIO OPEN UNISET (READ"
   IF RC = 0 THEN DO
      "VSAMIO LOCATE UNISET (KEY NWS"
      IF RC = 0 THEN DO FOREVER
         NREC = ''
         "VSAMIO READ UNISET (NEXT VAR NREC"
         IF RC <> 0 | LEFT(NREC, 3) <> 'NWS' THEN LEAVE
         NC = M4N.0 + 1 ; M4N.NC = STRIP(SUBSTR(NREC, 21)) ; M4N.0 = NC
      END
      "VSAMIO LOCATE UNISET (KEY " || BMKPREF
      IF RC = 0 THEN DO FOREVER
         BREC = ''
         "VSAMIO READ UNISET (NEXT VAR BREC"
         IF RC <> 0 | LEFT(BREC, LENGTH(BMKPREF)) <> BMKPREF THEN LEAVE
         BC = M4B.0 + 1
         M4B.BC = LEFT(STRIP(TRANSLATE(SUBSTR(BREC, 13, 8), ' ', '_')), 8) || ' ' || WORD(STRIP(SUBSTR(BREC, 21)), 1)
         M4B.0 = BC
         IF BC >= 5 THEN LEAVE
      END
      "VSAMIO CLOSE UNISET"
   END
   ADDRESS FSS
   IF M4N.0 = 0 THEN
      CALL FSSTEXT '  (No news yet - start TRDRTICK or explore the galaxy!)', 27, 1, , #PROT + #WHITE
   ELSE DO
      RN = 27
      DO NI = M4N.0 TO MAX(1, M4N.0 - 5) BY -1
         CALL FSSTEXT LEFT(M4N.NI, 78), RN, 1, , #PROT + #WHITE
         RN = RN + 1
      END
   END
   CALL FSSTEXT 'BOOKMARKS (A <name>):', 34, 1, , #PROT + #GREEN
   IF M4B.0 = 0 THEN
      CALL FSSTEXT '  (Press PF11 -> 3 to save sector bookmarks)', 35, 1, , #PROT + #TURQ
   ELSE DO BI = 1 TO M4B.0
      CALL FSSTEXT '  ' || M4B.BI, 34 + BI, 1, , #PROT + #YELLOW
   END
   RETURN

/* ===================================================================== */
/* COMMAND STACKING & PERSISTENT VSAM MACROS                             */
/* ===================================================================== */

MACRO_PUSH:
   /* Parse ';'-delimited command string into MACQ. (repeated REPS times) */
   PARSE ARG MSTR, MREPS
   MREPS = STRIP(MREPS)
   IF \DATATYPE(MREPS, 'W') | MREPS < 1 THEN MREPS = 1
   IF MREPS > 50 THEN MREPS = 50
   DROP MACQ.
   MACQ.0 = 0
   MACQ_POS = 1
   DO MR = 1 TO MREPS
      REST = MSTR
      DO FOREVER
         SP = POS(';', REST)
         IF SP = 0 THEN DO
            N = MACQ.0 + 1
            MACQ.N = STRIP(REST)
            MACQ.0 = N
            LEAVE
         END
         N = MACQ.0 + 1
         MACQ.N = STRIP(LEFT(REST, SP - 1))
         MACQ.0 = N
         REST = SUBSTR(REST, SP + 1)
      END
   END
   MAC_RUNNING = 1
   RETURN

MACRO_POP:
   /* Pops next queued token into MAC_KEY and MAC_VAL (empty = ENTER) */
   PARSE ARG DEFVAL
   TOK = STRIP(TRANSLATE(MACQ.MACQ_POS))
   MACQ_POS = MACQ_POS + 1
   IF MACQ_POS > MACQ.0 THEN DO
      MACQ.0 = 0
      MACQ_POS = 1
   END
   MAC_VAL = DEFVAL
   SELECT
      WHEN TOK = '' THEN MAC_KEY = #ENTER
      WHEN TOK = 'PF1'  | TOK = 'PFK01' THEN MAC_KEY = #PFK01
      WHEN TOK = 'PF3'  | TOK = 'PFK03' THEN MAC_KEY = #PFK03
      WHEN TOK = 'PF4'  | TOK = 'PFK04' THEN MAC_KEY = #PFK04
      WHEN TOK = 'PF5'  | TOK = 'PFK05' THEN MAC_KEY = #PFK05
      WHEN TOK = 'PF6'  | TOK = 'PFK06' THEN MAC_KEY = #PFK06
      WHEN TOK = 'PF7'  | TOK = 'PFK07' THEN MAC_KEY = #PFK07
      WHEN TOK = 'PF8'  | TOK = 'PFK08' THEN MAC_KEY = #PFK08
      WHEN TOK = 'PF9'  | TOK = 'PFK09' THEN MAC_KEY = #PFK09
      WHEN TOK = 'PF10' | TOK = 'PFK10' THEN MAC_KEY = #PFK10
      OTHERWISE DO
         MAC_KEY = #ENTER
         MAC_VAL = TOK
      END
   END
   RETURN

MACRO_ABORT:
   MACQ.0 = 0
   MACQ_POS = 1
   MAC_RUNNING = 0
   RETURN

HIST_REC:
   /* Record an interactive keypress/command in rolling history (max 40) */
   PARSE ARG HKEY, HVAL
   SELECT
      WHEN HKEY = #PFK03 THEN HTOK = 'PF3'
      WHEN HKEY = #PFK04 THEN HTOK = 'PF4'
      WHEN HKEY = #PFK05 THEN HTOK = 'PF5'
      WHEN HKEY = #PFK06 THEN HTOK = 'PF6'
      WHEN HKEY = #PFK07 THEN HTOK = 'PF7'
      WHEN HKEY = #PFK08 THEN HTOK = 'PF8'
      WHEN HKEY = #PFK09 THEN HTOK = 'PF9'
      WHEN HKEY = #PFK10 THEN HTOK = 'PF10'
      WHEN HKEY = #ENTER THEN HTOK = STRIP(TRANSLATE(HVAL))
      OTHERWISE RETURN
   END
   IF HIST.0 >= 40 THEN DO
      DO HI = 1 TO 39
         HN = HI + 1
         HIST.HI = HIST.HN
      END
      HIST.40 = HTOK
   END
   ELSE DO
      HN = HIST.0 + 1
      HIST.HN = HTOK
      HIST.0 = HN
   END
   RETURN

HIST_BUILD:
   /* Return the last COUNT recorded actions as a ';'-separated string */
   ARG HCNT
   IF HIST.0 = 0 THEN RETURN ''
   IF \DATATYPE(HCNT, 'W') | HCNT <= 0 | HCNT > HIST.0 THEN HCNT = HIST.0
   HSTART = HIST.0 - HCNT + 1
   HSTR = HIST.HSTART
   DO HI = HSTART + 1 TO HIST.0
      HSTR = HSTR || ';' || HIST.HI
   END
   RETURN HSTR

HIST_REPLAY:
   ARG HCNT HREPS
   IF HIST.0 = 0 THEN DO
      ERRMSG = 'No recent actions recorded yet.'
      RETURN
   END
   HCNT = STRIP(HCNT)
   IF HCNT = '' THEN HCNT = MIN(HIST.0, 10)
   IF \DATATYPE(HCNT, 'W') | HCNT < 1 THEN DO
      ERRMSG = 'Usage: REPLAY <count> <repeats>'
      RETURN
   END
   HSTR = HIST_BUILD(HCNT)
   CALL MACRO_PUSH HSTR, HREPS
   RETURN

MACRO_KEY:
   ARG MNAME
   MNAME = LEFT(STRIP(TRANSLATE(MNAME)), 8)
   RETURN FIXKEY('MAC' || LEFT(STRIP(UID), 8) || '_' || MNAME)

MACRO_CMD:
   PARSE ARG MACT MREST
   MACT = STRIP(TRANSLATE(MACT))
   SELECT
      WHEN MACT = '' | MACT = 'LIST' THEN CALL MACROSCREEN
      WHEN MACT = 'SAVE' THEN DO
         PARSE VALUE MREST WITH MNAME MTEXT
         CALL MACRO_SAVE MNAME, MTEXT
      END
      WHEN MACT = 'RUN' THEN DO
         PARSE VALUE MREST WITH MNAME MREPS
         CALL MACRO_RUN MNAME, MREPS
      END
      WHEN MACT = 'DEL' | MACT = 'DELETE' THEN DO
         CALL MACRO_DEL STRIP(MREST)
      END
      OTHERWISE
         ERRMSG = 'Usage: MACRO SAVE|RUN|DEL|LIST <name> <cmds>'
   END
   RETURN

MACRO_SAVE:
   PARSE ARG MNAME, MTEXT
   MNAME = STRIP(TRANSLATE(MNAME))
   MTEXT = STRIP(TRANSLATE(MTEXT))
   IF MNAME = '' | LENGTH(MNAME) > 8 | MTEXT = '' THEN DO
      ERRMSG = 'Usage: MACRO SAVE <name(1-8)> <cmd1;cmd2;...>'
      RETURN
   END
   MKEY = MACRO_KEY(MNAME)
   MREC = LEFT(MKEY || MTEXT, 256)
   ADDRESS TSO
   "VSAMIO OPEN UNISET (UPDATE"
   "VSAMIO READ UNISET (KEY " || MKEY || " UPDATE VAR DUMMYREC"
   "VSAMIO WRITE UNISET (KEY " || MKEY || " VAR MREC"
   WRC = RC
   "VSAMIO CLOSE UNISET"
   ADDRESS FSS
   IF WRC = 0 THEN
      ERRMSG = 'Macro ' || MNAME || ' saved.'
   ELSE
      ERRMSG = 'Failed to save macro ' || MNAME || ' (RC=' || WRC || ').'
   RETURN

MACRO_RUN:
   PARSE ARG MNAME, MREPS
   MNAME = STRIP(TRANSLATE(MNAME))
   IF MNAME = '' THEN DO
      ERRMSG = 'Usage: @<name> <repeat_count>'
      RETURN
   END
   MKEY = MACRO_KEY(MNAME)
   MREC = ''
   ADDRESS TSO
   "VSAMIO OPEN UNISET (READ"
   "VSAMIO READ UNISET (KEY " || MKEY || " VAR MREC"
   RRC = RC
   "VSAMIO CLOSE UNISET"
   ADDRESS FSS
   IF RRC <> 0 | LEFT(MREC, 20) <> MKEY THEN DO
      ERRMSG = 'Macro ' || MNAME || ' not found.'
      RETURN
   END
   MTEXT = STRIP(SUBSTR(MREC, 21))
   IF MTEXT = '' THEN DO
      ERRMSG = 'Macro ' || MNAME || ' is empty.'
      RETURN
   END
   CALL MACRO_PUSH MTEXT, MREPS
   RETURN

MACRO_DEL:
   ARG MNAME
   MNAME = STRIP(TRANSLATE(MNAME))
   IF MNAME = '' THEN RETURN
   MKEY = MACRO_KEY(MNAME)
   ADDRESS TSO
   "VSAMIO OPEN UNISET (UPDATE"
   "VSAMIO DELETE UNISET (KEY " || MKEY
   DRC = RC
   "VSAMIO CLOSE UNISET"
   ADDRESS FSS
   IF DRC = 0 THEN
      ERRMSG = 'Macro ' || MNAME || ' deleted.'
   ELSE
      ERRMSG = 'Macro ' || MNAME || ' not found.'
   RETURN

MACROSCREEN:
   /* Interactive Macro Manager (PF10 from Ship Status) */
   MACPREF = TRANSLATE('MAC' || LEFT(STRIP(UID), 8) || '_', '_', ' ')
   MMSG = COPIES(' ', 75)
   DEF_MN = ''
   DEF_MR = '1'
   DEF_MC = ''
   DO FOREVER
      DROP MNAMES. MTEXTS.
      MNAMES.0 = 0
      ADDRESS TSO
      "VSAMIO OPEN UNISET (READ"
      IF RC = 0 THEN DO
         "VSAMIO LOCATE UNISET (KEY " || MACPREF
         IF RC = 0 THEN DO FOREVER
            MREC = ''
            "VSAMIO READ UNISET (NEXT VAR MREC"
            IF RC <> 0 | LEFT(MREC, LENGTH(MACPREF)) <> MACPREF THEN LEAVE
            MC = MNAMES.0 + 1
            MNAMES.MC = STRIP(TRANSLATE(SUBSTR(MREC, 13, 8), ' ', '_'))
            MTEXTS.MC = STRIP(SUBSTR(MREC, 21))
            MNAMES.0 = MC
            IF MC >= 8 THEN LEAVE
         END
         "VSAMIO CLOSE UNISET"
      END

      RECENT_STR = HIST_BUILD(MIN(HIST.0, 16))
      ADDRESS FSS
      CALL FSSCLOSE
      CALL FSSINIT
      CALL FSSTITLE 'SAVED COMMAND MACROS (' || STRIP(UID) || ')', #PROT
      CALL FSSTEXT 'Name', 3, 3, , #PROT + #WHITE
      CALL FSSTEXT 'Command Sequence (; = sep, ;; = ENTER, PF3-PF10 = PF keys)', 3, 14, , #PROT + #WHITE
      IF MNAMES.0 = 0 THEN
         CALL FSSTEXT '(No macros saved yet - create one below or press PF6!)', 5, 3, , #PROT + #TURQ
      ELSE DO MI = 1 TO MNAMES.0
         CALL FSSTEXT LEFT(MNAMES.MI, 8), 4 + MI, 3, , #PROT + #YELLOW
         CALL FSSTEXT LEFT(MTEXTS.MI, 62), 4 + MI, 14, , #PROT + #GREEN
      END

      CALL FSSTEXT 'Macro Name (1-8):', 14, 3, , #PROT + #GREEN
      CALL FSSFIELD 'ZMNAME', 14, 22, 8, #YELLOW + #USCORE, DEF_MN || ' '
      CALL FSSTEXT 'Repeats (1-50):', 14, 36, , #PROT + #GREEN
      CALL FSSFIELD 'ZMREPS', 14, 53, 2, #YELLOW + #USCORE, DEF_MR || ' '
      CALL FSSTEXT 'Commands:', 16, 3, , #PROT + #GREEN
      CALL FSSFIELD 'ZMCMDS', 16, 14, 62, #YELLOW + #USCORE, DEF_MC || ' '

      IF RECENT_STR = '' THEN
         CALL FSSTEXT 'Recent: (none recorded yet)', 19, 3, , #PROT + #TURQ
      ELSE
         CALL FSSTEXT 'Recent (' || HIST.0 || '): ' || LEFT(RECENT_STR, 60), 19, 3, , #PROT + #TURQ
      CALL FSSTEXT '<ENTER> Run  <PF4> Save  <PF5> Del  <PF6> Grab Recent  <PF3> Back', 22, 3, , #PROT + #PINK
      CALL FSSTEXT LEFT(MMSG, 75), 24, 3, , #PROT + #YELLOW
      MMSG = COPIES(' ', 75)
      CALL FSSCURSOR 'ZMNAME'

      MK = FSSREFRESH()
      IN_N = STRIP(TRANSLATE(FSSFGET('ZMNAME')))
      IN_R = STRIP(FSSFGET('ZMREPS'))
      IN_C = STRIP(TRANSLATE(FSSFGET('ZMCMDS')))
      CALL FSSCLOSE

      DEF_MN = IN_N
      IF IN_R <> '' THEN DEF_MR = IN_R
      DEF_MC = IN_C

      SELECT
         WHEN MK = #PFK03 THEN RETURN
         WHEN MK = #PFK06 THEN DO
            IF RECENT_STR = '' THEN
               MMSG = 'No recent actions recorded yet.'
            ELSE DO
               DEF_MC = LEFT(RECENT_STR, 62)
               MMSG = 'Loaded recent actions into Commands - give it a name & PF4!'
            END
         END
         WHEN MK = #PFK04 THEN DO
            IF IN_N = '' | IN_C = '' THEN
               MMSG = 'Enter both Macro Name and Commands to save.'
            ELSE DO
               CALL MACRO_SAVE IN_N, IN_C
               MMSG = ERRMSG ; ERRMSG = COPIES(' ', 79)
            END
         END
         WHEN MK = #PFK05 THEN DO
            IF IN_N = '' THEN MMSG = 'Enter a Macro Name to delete.'
            ELSE DO
               CALL MACRO_DEL IN_N
               MMSG = ERRMSG ; ERRMSG = COPIES(' ', 79)
            END
         END
         WHEN MK = #ENTER THEN DO
            IF IN_N <> '' THEN DO
               CALL MACRO_RUN IN_N, IN_R
               IF MACQ.0 > 0 THEN RETURN
               MMSG = ERRMSG ; ERRMSG = COPIES(' ', 79)
            END
            ELSE IF IN_C <> '' THEN DO
               CALL MACRO_PUSH IN_C, IN_R
               RETURN
            END
         END
         OTHERWISE NOP
      END
   END
   RETURN

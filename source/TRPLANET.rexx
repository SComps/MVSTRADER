/* REXX */
/* PLANET LANDING & MENU-DRIVEN MANAGEMENT */
THISPLANET = STRIP(KPLANET)
IF THISPLANET = '' THEN DO
   ERRMSG = 'There is no planet in this sector.'
   RETURN
END

PLEAVING = 0
PLANERROR = COPIES(' ', 75)
CALL READPLANET THISPLANET
IF \DATATYPE(STRIP(PPROD_F), 'W') | STRIP(PPROD_F) < 1 THEN PPROD_F = 1
IF \DATATYPE(STRIP(PPROD_E), 'W') | STRIP(PPROD_E) < 1 THEN PPROD_E = 1
IF \DATATYPE(STRIP(PPROD_M), 'W') | STRIP(PPROD_M) < 1 THEN PPROD_M = 1
/* Enforce hostile / team planetary defenses before landing (outside Safe Zone) */
IF \IS_SAFEZONE(CURSEC) & STRIP(POWNER) <> '0' & STRIP(POWNER) <> '' & STRIP(POWNER) <> STRIP(USERID) THEN DO
   IF (STRIP(PPOSTURE) = '4' | STRIP(PPOSTURE) = '3') & STRIP(PFIGHTERS) > 0 THEN DO
      IF INVADE_PLANET() = 0 THEN RETURN
   END
END
DO WHILE PLEAVING = 0
   CALL SHOWPLANET
END
RETURN

INVADE_PLANET:
   CALL MACRO_ABORT
   IMSG = COPIES(' ', 75)
   DO FOREVER
      ADDRESS FSS
      CALL FSSCLOSE
      CALL FSSINIT
      CALL FSSTITLE 'PLANETARY DEFENSE ALERT - ' || STRIP(PNAME), #PROT + #RED
      CALL FSSTEXT 'Planet Owner:    ' || STRIP(POWNER), 4, 3, , #PROT + #YELLOW
      CALL FSSTEXT 'Planet Fighters: ' || STRIP(PFIGHTERS), 5, 3, , #PROT + #RED
      CALL FSSTEXT 'Your Fighters:   ' || STRIP(FIGHTERS), 7, 3, , #PROT + #GREEN
      CALL FSSTEXT 'Your Nukes:      ' || STRIP(NUKES), 8, 3, , #PROT + #TURQ
      CALL FSSTEXT 'Hostile orbital defenses block your landing approach!', 10, 3, , #PROT + #WHITE
      CALL FSSTEXT '<ENTER> Launch Fighter Assault   <PFK04> Fire Nuke   <PFK03> Retreat', 22, 3, , #PROT + #PINK
      CALL FSSTEXT LEFT(IMSG, 75), 24, 3, , #PROT + #YELLOW
      IMSG = COPIES(' ', 75)
      IK = FSSREFRESH()
      CALL FSSCLOSE

      IF IK = #PFK03 THEN DO
         ERRMSG = 'Aborted landing at defended planet ' || STRIP(PNAME) || '.'
         RETURN 0
      END
      IF IK = #PFK04 THEN DO
         IF STRIP(NUKES) <= 0 THEN DO
            IMSG = 'You have no Nukes onboard!'
            ITERATE
         END
         NUKES = STRIP(NUKES) - 1
         KILLPCT = RANDOM(40, 60)
         KILLED = MAX(1, TRUNC((STRIP(PFIGHTERS) * KILLPCT) / 100))
         PFIGHTERS = MAX(0, STRIP(PFIGHTERS) - KILLED)
         CALL UPDATEUSER
         CALL UPDATEPLANET
         IMSG = 'Direct hit! Nuke wiped out ' || KILLED || ' planetary fighters!'
         IF PFIGHTERS = 0 THEN DO
            OLD_OWN = STRIP(POWNER)
            POWNER = STRIP(USERID)
            PPOSTURE = '0'
            CALL UPDATEPLANET
            CALL SEND_MAIL OLD_OWN, STRIP(HANDLE) || ' nuked & captured your planet ' || STRIP(PNAME) || '!'
            CALL ADDNEWS STRIP(HANDLE) || ' captured planet ' || STRIP(PNAME) || '!'
            PLANERROR = 'Planetary defenses eliminated! You now control ' || STRIP(PNAME) || '!'
            RETURN 1
         END
         ITERATE
      END
      IF IK = #ENTER THEN DO
         IF STRIP(FIGHTERS) <= 0 THEN DO
            IMSG = 'You have no fighters left to assault the planet!'
            ITERATE
         END
         MY_F = STRIP(FIGHTERS)
         PL_F = STRIP(PFIGHTERS)
         WAVE = MIN(MY_F, PL_F)
         MY_LOSS = TRUNC(WAVE * (RANDOM(35, 65) / 100))
         PL_LOSS = TRUNC(WAVE * (RANDOM(45, 80) / 100))
         FIGHTERS  = MAX(0, MY_F - MY_LOSS)
         PFIGHTERS = MAX(0, PL_F - PL_LOSS)
         CALL UPDATEUSER
         CALL UPDATEPLANET
         IF PFIGHTERS = 0 THEN DO
            OLD_OWN = STRIP(POWNER)
            POWNER = STRIP(USERID)
            PPOSTURE = '0'
            CALL UPDATEPLANET
            CALL SEND_MAIL OLD_OWN, STRIP(HANDLE) || ' conquered your planet ' || STRIP(PNAME) || '!'
            CALL ADDNEWS STRIP(HANDLE) || ' conquered planet ' || STRIP(PNAME) || '!'
            PLANERROR = 'Victory! You conquered ' || STRIP(PNAME) || ' (lost ' || MY_LOSS || ' fighters).'
            RETURN 1
         END
         IMSG = 'Assault wave: destroyed ' || PL_LOSS || ' enemy fighters, lost ' || MY_LOSS || '.'
      END
   END
   RETURN 0

SHOWPLANET:
   ADDRESS FSS
   IF STRIP(POWNER) = '0' | STRIP(POWNER) = '' THEN
      ZPOWNER = 'Unclaimed'
   ELSE
      ZPOWNER = STRIP(POWNER)

   SELECT
      WHEN STRIP(PPOSTURE) = '4' THEN POSTR = 'HOSTILE'
      WHEN STRIP(PPOSTURE) = '3' THEN POSTR = 'TEAM DEFENSIVE'
      WHEN STRIP(PPOSTURE) = '2' THEN POSTR = 'NEGOTIATING'
      WHEN STRIP(PPOSTURE) = '1' THEN POSTR = 'FRIENDLY'
      OTHERWISE POSTR = 'OPEN'
   END
   FREEHOLDS = STRIP(HOLDS) - (STRIP(FOOD) + STRIP(EQUIP) + STRIP(MATL))

   CALL FSSCLOSE
   CALL FSSINIT
   CALL FSSTITLE 'PLANETARY CONTROL - ' || STRIP(PNAME), #PROT
   CALL FSSTEXT 'Owner: ' || ZPOWNER, 3, 3, , #PROT + #YELLOW
   CALL FSSTEXT 'Defense: ' || POSTR, 3, 32, , #PROT + #TURQ
   CALL FSSTEXT 'Free Holds: ' || FREEHOLDS || '/' || STRIP(HOLDS), 3, 56, , #PROT + #WHITE

   CALL FSSTEXT 'Resource', 5, 3, , #PROT + #WHITE
   CALL FSSTEXT 'On Planet', 5, 25, , #PROT + #WHITE
   CALL FSSTEXT 'On Ship', 5, 45, , #PROT + #WHITE
   CALL FSSTEXT 'Prod/Tick', 5, 62, , #PROT + #WHITE

   CALL FSSTEXT '1. Food', 7, 3, , #PROT + #GREEN
   CALL FSSTEXT RIGHTADJ(PFOOD, 12), 7, 25, , #PROT + #YELLOW
   CALL FSSTEXT RIGHTADJ(FOOD, 12), 7, 45, , #PROT + #WHITE
   CALL FSSTEXT STRIP(PPROD_F) || '/10', 7, 64, , #PROT + #TURQ

   CALL FSSTEXT '2. Equipment', 8, 3, , #PROT + #GREEN
   CALL FSSTEXT RIGHTADJ(PEQUIP, 12), 8, 25, , #PROT + #YELLOW
   CALL FSSTEXT RIGHTADJ(EQUIP, 12), 8, 45, , #PROT + #WHITE
   CALL FSSTEXT STRIP(PPROD_E) || '/20', 8, 64, , #PROT + #TURQ

   CALL FSSTEXT '3. Material', 9, 3, , #PROT + #GREEN
   CALL FSSTEXT RIGHTADJ(PMATL, 12), 9, 25, , #PROT + #YELLOW
   CALL FSSTEXT RIGHTADJ(MATL, 12), 9, 45, , #PROT + #WHITE
   CALL FSSTEXT STRIP(PPROD_M) || '/30', 9, 64, , #PROT + #TURQ

   CALL FSSTEXT '4. Credits (Bank)', 10, 3, , #PROT + #GREEN
   CALL FSSTEXT RIGHTADJ(PMONEY, 12), 10, 25, , #PROT + #YELLOW
   CALL FSSTEXT RIGHTADJ(MONEY, 12), 10, 45, , #PROT + #WHITE

   CALL FSSTEXT '5. Fighters', 11, 3, , #PROT + #GREEN
   CALL FSSTEXT RIGHTADJ(PFIGHTERS, 12), 11, 25, , #PROT + #YELLOW
   CALL FSSTEXT RIGHTADJ(FIGHTERS, 12), 11, 45, , #PROT + #WHITE

   CALL FSSTEXT '6. Mines', 12, 3, , #PROT + #GREEN
   CALL FSSTEXT RIGHTADJ(PMINES, 12), 12, 25, , #PROT + #YELLOW
   CALL FSSTEXT RIGHTADJ(MINES, 12), 12, 45, , #PROT + #WHITE

   CALL FSSTEXT '7. Genesis Devices', 13, 3, , #PROT + #GREEN
   CALL FSSTEXT RIGHTADJ(PGENDEV, 12), 13, 25, , #PROT + #YELLOW
   CALL FSSTEXT RIGHTADJ(GENDEV, 12), 13, 45, , #PROT + #WHITE

   CALL FSSTEXT 'Select resource (1-7) to Take / Leave:', 16, 3, , #PROT + #GREEN
   CALL FSSFIELD 'ZSEL', 16, 43, 1, #YELLOW + #USCORE, ''

   CALL FSSTEXT 'Planet Actions:', 18, 3, , #PROT + #TURQ
   CALL FSSTEXT '<PF4> Claim/Rename  <PF5> Upgrade Holds  <PF6> Defense Posture', 19, 3, , #PROT + #WHITE
   CALL FSSTEXT '<PF7> Invest Prod   <PF8> Take All Cargo <PF9> Destroy Planet', 20, 3, , #PROT + #WHITE
   CALL FSSTEXT '<ENTER> Transfer Resource   <PFK03> Liftoff', 22, 3, , #PROT + #PINK
   CALL FSSTEXT LEFT(PLANERROR, 75), 24, 3, , #PROT + #YELLOW
   PLANERROR = COPIES(' ', 75)

   IF MACQ_POS <= MACQ.0 THEN DO
      CALL MACRO_POP ''
      RKEY = MAC_KEY
      PSEL = MAC_VAL
   END
   ELSE DO
      CALL FSSCURSOR 'ZSEL'
      RKEY = FSSREFRESH()
      PSEL = STRIP(FSSFGET('ZSEL'))
      CALL HIST_REC RKEY, PSEL
   END
   CALL FSSCLOSE

   SELECT
      WHEN RKEY = #PFK03 THEN PLEAVING = 1
      WHEN RKEY = #PFK04 THEN CALL CLAIMPLANET
      WHEN RKEY = #PFK05 THEN CALL ADDHOLDS
      WHEN RKEY = #PFK06 THEN CALL DEFENSESCREEN
      WHEN RKEY = #PFK07 THEN CALL INVEST_PROD
      WHEN RKEY = #PFK08 THEN CALL TAKE_ALL
      WHEN RKEY = #PFK09 THEN CALL DESTROY_PLANET
      WHEN RKEY = #ENTER THEN DO
         IF WORDPOS(PSEL, '1 2 3 4 5 6 7') > 0 THEN
            CALL TRANSFER_ITEM PSEL
         ELSE IF PSEL <> '' THEN
            PLANERROR = 'Enter 1-7 to transfer a resource, or use PF4/PF5/PF6.'
      END
      OTHERWISE NOP
   END
   RETURN

CANACCESS:
   IF STRIP(POWNER) = '0' | STRIP(POWNER) = '' | STRIP(POWNER) = STRIP(USERID) THEN
      RETURN 1
   PLANERROR = 'Access denied: this planet is owned by ' || STRIP(POWNER) || '.'
   RETURN 0

TRANSFER_ITEM:
   ARG ITEMNO
   IF \CANACCESS() THEN RETURN

   IS_CARGO = (ITEMNO <= 3)
   FREEHOLDS = STRIP(HOLDS) - (STRIP(FOOD) + STRIP(EQUIP) + STRIP(MATL))
   SELECT
      WHEN ITEMNO = 1 THEN DO ; INAME = 'Food' ; PVAL = STRIP(PFOOD) ; SVAL = STRIP(FOOD) ; END
      WHEN ITEMNO = 2 THEN DO ; INAME = 'Equipment' ; PVAL = STRIP(PEQUIP) ; SVAL = STRIP(EQUIP) ; END
      WHEN ITEMNO = 3 THEN DO ; INAME = 'Material' ; PVAL = STRIP(PMATL) ; SVAL = STRIP(MATL) ; END
      WHEN ITEMNO = 4 THEN DO ; INAME = 'Credits' ; PVAL = STRIP(PMONEY) ; SVAL = STRIP(MONEY) ; END
      WHEN ITEMNO = 5 THEN DO ; INAME = 'Fighters' ; PVAL = STRIP(PFIGHTERS) ; SVAL = STRIP(FIGHTERS) ; END
      WHEN ITEMNO = 6 THEN DO ; INAME = 'Mines' ; PVAL = STRIP(PMINES) ; SVAL = STRIP(MINES) ; END
      OTHERWISE DO ; INAME = 'Genesis Devices' ; PVAL = STRIP(PGENDEV) ; SVAL = STRIP(GENDEV) ; END
   END

   IF IS_CARGO THEN MAXTAKE = MIN(PVAL, FREEHOLDS)
   ELSE MAXTAKE = PVAL
   MAXLEAVE = SVAL

   IF MAXTAKE > 0 THEN DO
      DEF_ACT = 'T' ; DEF_AMT = MAXTAKE
   END
   ELSE DO
      DEF_ACT = 'L' ; DEF_AMT = MAXLEAVE
   END
   TMSG = COPIES(' ', 75)

   DO FOREVER
      ADDRESS FSS
      CALL FSSINIT
      CALL FSSTITLE 'PLANET TRANSFER - ' || INAME, #PROT
      CALL FSSTEXT 'On Planet:   ' || PVAL, 4, 3, , #PROT + #YELLOW
      CALL FSSTEXT 'On Ship:     ' || SVAL, 5, 3, , #PROT + #WHITE
      IF IS_CARGO THEN
         CALL FSSTEXT 'Free Holds:  ' || FREEHOLDS || ' / ' || STRIP(HOLDS), 6, 3, , #PROT + #TURQ

      CALL FSSTEXT 'Action (T=Take to ship, L=Leave on planet):', 9, 3, , #PROT + #GREEN
      CALL FSSFIELD 'ZACT', 9, 48, 1, #YELLOW + #USCORE, DEF_ACT
      CALL FSSTEXT 'Amount:', 11, 3, , #PROT + #GREEN
      CALL FSSFIELD 'ZAMT', 11, 16, 12, #YELLOW + #USCORE, DEF_AMT || ' '

      CALL FSSTEXT 'Quick Shortcuts:', 15, 3, , #PROT + #TURQ
      CALL FSSTEXT '<PFK04> Take MAX (' || MAXTAKE || ')   <PFK05> Leave ALL (' || MAXLEAVE || ')', 16, 5, , #PROT + #WHITE
      CALL FSSTEXT '<ENTER> Transfer   <PFK03> Back to Planet Menu', 22, 3, , #PROT + #PINK
      CALL FSSTEXT LEFT(TMSG, 75), 24, 3, , #PROT + #RED
      TMSG = COPIES(' ', 75)
      IF MACQ_POS <= MACQ.0 THEN DO
         CALL MACRO_POP DEF_AMT
         TKEY = MAC_KEY
         ACT = DEF_ACT
         AMT = MAC_VAL
      END
      ELSE DO
         CALL FSSCURSOR 'ZAMT'
         TKEY = FSSREFRESH()
         ACT = STRIP(TRANSLATE(FSSFGET('ZACT')))
         AMT = STRIP(FSSFGET('ZAMT'))
         IF AMT = DEF_AMT THEN CALL HIST_REC TKEY, ''
         ELSE CALL HIST_REC TKEY, AMT
      END
      CALL FSSCLOSE

      IF TKEY = #PFK03 THEN RETURN
      IF TKEY = #PFK04 THEN DO
         ACT = 'T' ; AMT = MAXTAKE
      END
      ELSE IF TKEY = #PFK05 THEN DO
         ACT = 'L' ; AMT = MAXLEAVE
      END
      ELSE IF TKEY <> #ENTER THEN ITERATE

      IF ACT <> 'T' & ACT <> 'L' THEN DO
         TMSG = 'Action must be T (Take) or L (Leave).'
         ITERATE
      END
      IF \DATATYPE(AMT, 'W') | AMT <= 0 THEN DO
         TMSG = 'Nothing to transfer (amount must be greater than 0).'
         ITERATE
      END
      DEF_ACT = ACT
      DEF_AMT = AMT

      IF ACT = 'T' THEN DO
         IF AMT > PVAL THEN DO
            TMSG = 'Planet only has ' || PVAL || ' ' || INAME || '.'
            ITERATE
         END
         IF IS_CARGO & AMT > FREEHOLDS THEN DO
            TMSG = 'Not enough free holds (' || FREEHOLDS || ' available).'
            ITERATE
         END
         NEWP = PVAL - AMT
         NEWS = SVAL + AMT
         PLANERROR = 'Loaded ' || AMT || ' ' || INAME || ' onto your ship.'
      END
      ELSE DO
         IF AMT > SVAL THEN DO
            TMSG = 'You only have ' || SVAL || ' ' || INAME || ' onboard.'
            ITERATE
         END
         NEWP = PVAL + AMT
         NEWS = SVAL - AMT
         PLANERROR = 'Stored ' || AMT || ' ' || INAME || ' on the planet.'
      END

      SELECT
         WHEN ITEMNO = 1 THEN DO ; PFOOD = NEWP ; FOOD = NEWS ; END
         WHEN ITEMNO = 2 THEN DO ; PEQUIP = NEWP ; EQUIP = NEWS ; END
         WHEN ITEMNO = 3 THEN DO ; PMATL = NEWP ; MATL = NEWS ; END
         WHEN ITEMNO = 4 THEN DO ; PMONEY = NEWP ; MONEY = NEWS ; END
         WHEN ITEMNO = 5 THEN DO ; PFIGHTERS = NEWP ; FIGHTERS = NEWS ; END
         WHEN ITEMNO = 6 THEN DO ; PMINES = NEWP ; MINES = NEWS ; END
         OTHERWISE DO ; PGENDEV = NEWP ; GENDEV = NEWS ; END
      END
      CALL UPDATEUSER
      CALL UPDATEPLANET
      RETURN
   END
   RETURN

DEFENSESCREEN:
   IF STRIP(POWNER) <> STRIP(USERID) THEN DO
      PLANERROR = 'Only the planet owner may change defense posture.'
      RETURN
   END
   ADDRESS FSS
   CALL FSSINIT
   CALL FSSTITLE 'PLANETARY DEFENSE POSTURE', #PROT
   CALL FSSTEXT 'Select defense posture for ' || STRIP(PNAME) || ':', 4, 3, , #PROT + #WHITE
   CALL FSSTEXT '0 - OPEN           (All ships may land freely)', 6, 5, , #PROT + #GREEN
   CALL FSSTEXT '1 - FRIENDLY       (Friendly greeting)', 7, 5, , #PROT + #GREEN
   CALL FSSTEXT '2 - NEGOTIATING    (Caution / diplomacy)', 8, 5, , #PROT + #YELLOW
   CALL FSSTEXT '3 - TEAM DEFENSIVE (Defend against non-team ships)', 9, 5, , #PROT + #YELLOW
   CALL FSSTEXT '4 - HOSTILE        (Attack intruders on sight)', 10, 5, , #PROT + #RED
   CALL FSSTEXT 'Posture (0-4):', 13, 3, , #PROT + #TURQ
   CALL FSSFIELD 'ZPOST', 13, 20, 1, #YELLOW + #USCORE, STRIP(PPOSTURE)
   CALL FSSTEXT '<ENTER> Save   <PFK03> Cancel', 22, 3, , #PROT + #PINK
   CALL FSSCURSOR 'ZPOST'
   DO FOREVER
      DKEY = FSSREFRESH()
      IF DKEY = #PFK03 THEN LEAVE
      NP = STRIP(FSSFGET('ZPOST'))
      IF DKEY = #ENTER THEN DO
         IF WORDPOS(NP, '0 1 2 3 4') = 0 THEN DO
            CALL FSSZERRSM 'ENTER 0 TO 4'
            ITERATE
         END
         PPOSTURE = NP
         CALL UPDATEPLANET
         PLANERROR = 'Defense posture updated.'
         LEAVE
      END
   END
   CALL FSSCLOSE
   RETURN

ADDHOLDS:
   ADDRESS FSS
   CALL FSSINIT
   CALL FSSTITLE 'SHIP CARGO UPGRADE', #PROT
   CALL FSSTEXT 'You currently have ' || STRIP(HOLDS) || ' holds onboard.', 4, 3, , #PROT + #GREEN
   CALL FSSTEXT 'Available credits: ' || STRIP(MONEY), 5, 3, , #PROT + #GREEN
   PURCH = 0
   HOLD_PRICE = 150 + RANDOM(0, 200)
   HOLD_MULT = STRIP(HOLDS) / 1000
   IF HOLD_MULT < 1 THEN HOLD_MULT = 1
   FINAL_PRICE = TRUNC(HOLD_PRICE * HOLD_MULT, 0)
   CALL SHIP_STATS STRIP(SHIP)
   HULL_ROOM = MAX(0, SH_MAXH - STRIP(HOLDS))
   MAX_AFFORD = MIN(HULL_ROOM, TRUNC(STRIP(MONEY) / FINAL_PRICE))
   CALL FSSTEXT 'Price per hold: ' || FINAL_PRICE || ' cr (hull max ' || SH_MAXH || ', buyable ' || MAX_AFFORD || ')', 7, 3, , #PROT + #YELLOW
   CALL FSSTEXT 'Additional holds:', 9, 3, , #PROT + #GREEN
   CALL FSSFIELD 'ZHOLDS', 9, 22, 6, #YELLOW + #USCORE, MAX_AFFORD || ' '
   CALL FSSTEXT 'Cost to install:', 11, 3, , #PROT + #GREEN
   CALL FSSFIELD 'ZPURCH', 11, 22, 12, #PROT + #YELLOW, (MAX_AFFORD * FINAL_PRICE) || ' '
   CALL FSSTEXT 'Holds let you carry more cargo for trading. Prices scale with the', 14, 3, , #PROT + #TURQ
   CALL FSSTEXT 'number of holds you already own. Dealers never buy holds back!', 15, 3, , #PROT + #TURQ
   CALL FSSTEXT '<ENTER> Calculate   <PFK10> Complete Purchase   <PFK03> Cancel', 22, 3, , #PROT + #PINK
   CALL FSSCURSOR 'ZHOLDS'
   DO FOREVER
      HKEY = FSSREFRESH()
      IF HKEY = #PFK03 THEN LEAVE
      CALL FSSCURSOR 'ZHOLDS'
      NEW_HOLDS = STRIP(FSSFGET('ZHOLDS'))
      IF \DATATYPE(NEW_HOLDS, 'W') | NEW_HOLDS <= 0 THEN DO
         CALL FSSTEXT LEFT("Hey pal! We sell holds here, not buy. Enter a positive number!", 75), 24, 3, , #PROT + #RED
         ITERATE
      END
      IF NEW_HOLDS > HULL_ROOM THEN DO
         CALL FSSTEXT LEFT('Your ' || SH_CLASS || ' hull can only add ' || HULL_ROOM || ' more holds.', 75), 24, 3, , #PROT + #RED
         ITERATE
      END
      PURCH = NEW_HOLDS * FINAL_PRICE
      CALL FSSFSET 'ZPURCH', PURCH
      IF PURCH > STRIP(MONEY) THEN DO
         CALL FSSTEXT LEFT('You do not have enough credits to complete this transaction.', 75), 24, 3, , #PROT + #RED
         ITERATE
      END
      CALL FSSTEXT COPIES(' ', 75), 24, 3, , #PROT + #WHITE
      IF HKEY = #PFK10 THEN DO
         MONEY = STRIP(MONEY) - PURCH
         HOLDS = STRIP(HOLDS) + NEW_HOLDS
         CALL UPDATEUSER
         PLANERROR = 'Installed ' || NEW_HOLDS || ' additional holds for ' || PURCH || ' credits.'
         LEAVE
      END
   END
   CALL FSSCLOSE
   RETURN

CLAIMPLANET:
   IF STRIP(POWNER) = 'FED' | IS_SAFEZONE(CURSEC) THEN DO
      PLANERROR = 'Planets inside the Federation Safe Zone cannot be claimed.'
      RETURN
   END
   IF STRIP(POWNER) <> STRIP(USERID) & STRIP(POWNER) <> '0' & STRIP(POWNER) <> '' THEN DO
      PLANERROR = 'This planet is already owned by ' || STRIP(POWNER) || '.'
      RETURN
   END
   ADDRESS FSS
   CALL FSSINIT
   CALL FSSTITLE 'PLANETARY REGISTRATION', #PROT
   CALL FSSTEXT 'New planet name:', 5, 4, , #PROT + #GREEN
   CALL FSSFIELD 'ZPLANET', 5, 22, 30, #YELLOW + #USCORE, STRIP(PNAME)
   CALL FSSCURSOR 'ZPLANET'
   CALL FSSTEXT '<ENTER> Register Claim   <PFK03> Cancel', 22, 3, , #PROT + #PINK
   CPLEAVING = 0
   DO UNTIL CPLEAVING = 1
      LKEY = FSSREFRESH()
      IF LKEY = #PFK03 THEN DO
         CPLEAVING = 1
         ITERATE
      END
      IF LKEY = #ENTER THEN DO
         RPLANET = STRIP(FSSFGET('ZPLANET'))
         IF RPLANET = '' THEN DO
            CALL FSSZERRSM 'NAME CANNOT BE BLANK'
            ITERATE
         END
         PNAME = RPLANET
         POWNER = USERID
         CALL UPDATEPLANET
         CPLEAVING = 1
         PLANERROR = 'You are the owner of ' || PNAME || '. Defend it well.'
      END
   END
   CALL FSSCLOSE
   RETURN

INVEST_PROD:
   IF \CANACCESS() THEN RETURN
   IF IS_SAFEZONE(CURSEC) | STRIP(POWNER) = 'FED' THEN DO
      PLANERROR = 'Federation Safe Zone worlds cannot be privately developed.'
      RETURN
   END
   ADDRESS FSS
   CALL FSSINIT
   CALL FSSTITLE 'PLANETARY PRODUCTIVITY INVESTMENT', #PROT
   CALL FSSTEXT 'Planet: ' || STRIP(PNAME) || '   Credits: ' || STRIP(MONEY), 3, 3, , #PROT + #YELLOW
   CALL FSSTEXT '1. Food Production      (500 cr/lvl, current ' || STRIP(PPROD_F) || '/10)', 6, 3, , #PROT + #GREEN
   CALL FSSTEXT '2. Equipment Production (700 cr/lvl, current ' || STRIP(PPROD_E) || '/20)', 7, 3, , #PROT + #GREEN
   CALL FSSTEXT '3. Material Production  (100 cr/lvl, current ' || STRIP(PPROD_M) || '/30)', 8, 3, , #PROT + #GREEN
   CALL FSSTEXT 'Select commodity (1-3):', 11, 3, , #PROT + #TURQ
   CALL FSSFIELD 'ZPI', 11, 28, 1, #YELLOW + #USCORE, ''
   CALL FSSTEXT 'Levels to add:', 13, 3, , #PROT + #TURQ
   CALL FSSFIELD 'ZPL', 13, 28, 3, #YELLOW + #USCORE, '1 '
   CALL FSSTEXT '<ENTER> Invest   <PFK03> Cancel', 22, 3, , #PROT + #PINK
   CALL FSSCURSOR 'ZPI'
   PK = FSSREFRESH()
   PI = STRIP(FSSFGET('ZPI'))
   PL = STRIP(FSSFGET('ZPL'))
   CALL FSSCLOSE
   IF PK <> #ENTER | WORDPOS(PI, '1 2 3') = 0 THEN RETURN
   IF \DATATYPE(PL, 'W') | PL <= 0 THEN DO
      PLANERROR = 'Enter a positive number of levels.'
      RETURN
   END
   SELECT
      WHEN PI = '1' THEN DO ; UCOST = 500 ; CURP = STRIP(PPROD_F) ; MAXP = 10 ; PN = 'Food' ; END
      WHEN PI = '2' THEN DO ; UCOST = 700 ; CURP = STRIP(PPROD_E) ; MAXP = 20 ; PN = 'Equipment' ; END
      OTHERWISE DO ; UCOST = 100 ; CURP = STRIP(PPROD_M) ; MAXP = 30 ; PN = 'Material' ; END
   END
   IF CURP + PL > MAXP THEN DO
      PLANERROR = PN || ' productivity cannot exceed ' || MAXP || '.'
      RETURN
   END
   COST = UCOST * PL
   IF COST > STRIP(MONEY) THEN DO
      PLANERROR = 'Need ' || COST || ' credits to upgrade ' || PN || ' productivity.'
      RETURN
   END
   MONEY = STRIP(MONEY) - COST
   SELECT
      WHEN PI = '1' THEN PPROD_F = CURP + PL
      WHEN PI = '2' THEN PPROD_E = CURP + PL
      OTHERWISE PPROD_M = CURP + PL
   END
   CALL UPDATEUSER
   CALL UPDATEPLANET
   PLANERROR = 'Upgraded ' || PN || ' productivity by +' || PL || ' for ' || COST || ' credits!'
   RETURN

TAKE_ALL:
   IF \CANACCESS() THEN RETURN
   FREEH = STRIP(HOLDS) - (STRIP(FOOD) + STRIP(EQUIP) + STRIP(MATL))
   IF FREEH <= 0 THEN DO
      PLANERROR = 'Your cargo holds are already full!'
      RETURN
   END
   /* Fill holds highest-value first: Equipment -> Material -> Food */
   TE = MIN(FREEH, STRIP(PEQUIP))
   FREEH = FREEH - TE ; PEQUIP = STRIP(PEQUIP) - TE ; EQUIP = STRIP(EQUIP) + TE
   TM = MIN(FREEH, STRIP(PMATL))
   FREEH = FREEH - TM ; PMATL = STRIP(PMATL) - TM ; MATL = STRIP(MATL) + TM
   TF = MIN(FREEH, STRIP(PFOOD))
   FREEH = FREEH - TF ; PFOOD = STRIP(PFOOD) - TF ; FOOD = STRIP(FOOD) + TF
   TOT = TE + TM + TF
   IF TOT = 0 THEN DO
      PLANERROR = 'Planet has no commodities available to load.'
      RETURN
   END
   CALL UPDATEUSER
   CALL UPDATEPLANET
   PLANERROR = 'Loaded ' || TOT || ' holds (Eqp:' || TE || ' Mat:' || TM || ' Food:' || TF || ').'
   RETURN

DESTROY_PLANET:
   IF IS_SAFEZONE(CURSEC) | STRIP(POWNER) = 'FED' THEN DO
      PLANERROR = 'Federation worlds cannot be destroyed!'
      RETURN
   END
   IF STRIP(FIGHTERS) < 50 THEN DO
      PLANERROR = 'Computer forecasts 30 fighter losses; need at least 50 fighters.'
      RETURN
   END
   ADDRESS FSS
   CALL FSSINIT
   CALL FSSTITLE '*** DESTROY PLANET - ' || STRIP(PNAME) || ' ***', #PROT + #RED
   CALL FSSTEXT 'WARNING: Obliterating this planet will cost 30 fighters and', 5, 3, , #PROT + #YELLOW
   CALL FSSTEXT 'permanently erase the planet and all resources on its surface!', 6, 3, , #PROT + #YELLOW
   CALL FSSTEXT 'Type YES to confirm planetary destruction:', 10, 3, , #PROT + #RED
   CALL FSSFIELD 'ZCONF', 10, 47, 3, #YELLOW + #USCORE, ''
   CALL FSSTEXT '<ENTER> Detonate   <PFK03> Abort', 22, 3, , #PROT + #PINK
   CALL FSSCURSOR 'ZCONF'
   DK = FSSREFRESH()
   DC = STRIP(TRANSLATE(FSSFGET('ZCONF')))
   CALL FSSCLOSE
   IF DK <> #ENTER | DC <> 'YES' THEN RETURN

   DNAME = STRIP(PNAME)
   DPKEY = STRIP(PLAKEY)
   OLD_OWN = STRIP(POWNER)
   FIGHTERS = MAX(0, STRIP(FIGHTERS) - 30)
   KPLANET = ''
   CALL WRITESECTOR
   CALL UPDATEUSER
   ADDRESS TSO
   "VSAMIO OPEN UNISET (UPDATE"
   IF RC = 0 THEN DO
      "VSAMIO DELETE UNISET (KEY " || DPKEY
      "VSAMIO CLOSE UNISET"
   END
   ADDRESS FSS
   CALL ADDNEWS STRIP(HANDLE) || ' destroyed planet ' || DNAME || ' in sector ' || STRIP(CURSEC) || '!'
   CALL SEND_MAIL STRIP(UID), 'Imperial Trade Command: Do that again and we dispatch War Rocket Ajax!'
   IF OLD_OWN <> '' & OLD_OWN <> '0' & OLD_OWN <> STRIP(UID) THEN
      CALL SEND_MAIL OLD_OWN, STRIP(HANDLE) || ' destroyed your planet ' || DNAME || '!'
   ERRMSG = 'Planet ' || DNAME || ' obliterated! Lost 30 fighters in the shockwave.'
   PLEAVING = 1
   RETURN

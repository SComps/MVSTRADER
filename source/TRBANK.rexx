/* REXX */
/* GALACTIC BANK - SAVINGS (+2%/tick) & LOANS (+8%/tick) */
CALL LOADBANK
BMSG = COPIES(' ', 75)
BLEAVING = 0
DO WHILE BLEAVING = 0
   CALL BANKSCREEN
END
RETURN

LOADBANK:
   BNKKEY_L = FIXKEY('BNK' || STRIP(UID))
   B_REC = ''
   ADDRESS TSO
   "VSAMIO OPEN UNISET (READ"
   "VSAMIO READ UNISET (KEY " || BNKKEY_L || " VAR B_REC"
   RRC = RC
   "VSAMIO CLOSE UNISET"
   ADDRESS FSS
   IF RRC = 0 & LEFT(B_REC, 20) = BNKKEY_L THEN DO
      CALL SPLITRECORD 'BANK', B_REC
      IF \DATATYPE(STRIP(BSAVINGS), 'W') THEN BSAVINGS = 0
      IF \DATATYPE(STRIP(BLOAN), 'W') THEN BLOAN = 0
      IF \DATATYPE(STRIP(BCREDIT), 'W') THEN BCREDIT = 600
      IF \DATATYPE(STRIP(BTICKS), 'W') THEN BTICKS = 0
   END
   ELSE DO
      CALL SPLITRECORD 'BANK', ''
      BNKKEY = BNKKEY_L
      BUSERID = STRIP(UID)
      BSAVINGS = 0
      BLOAN = 0
      BCREDIT = 600
      BTICKS = 0
      CALL SAVEBANK
   END
   RETURN

SAVEBANK:
   BNKKEY = FIXKEY('BNK' || STRIP(UID))
   BUSERID = STRIP(UID)
   B_REC = LEFT(SETRECORD('BANK'), 256)
   ADDRESS TSO
   "VSAMIO OPEN UNISET (UPDATE"
   "VSAMIO READ UNISET (KEY " || BNKKEY || " UPDATE VAR DUMMYREC"
   "VSAMIO WRITE UNISET (KEY " || BNKKEY || " VAR B_REC"
   "VSAMIO CLOSE UNISET"
   ADDRESS FSS
   RETURN

CALC_LIMIT:
   /* Credit limit scales with holds, savings, and credit rating */
   BASE_LIM = MAX(50000, (STRIP(HOLDS) * 1000) + STRIP(BSAVINGS))
   RATE_PCT = MAX(25, MIN(150, TRUNC(STRIP(BCREDIT) / 6)))
   MAX_LIM = TRUNC((BASE_LIM * RATE_PCT) / 100)
   IF MAX_LIM > 2000000 THEN MAX_LIM = 2000000
   AVAIL_LOAN = MAX(0, MAX_LIM - STRIP(BLOAN))
   IF STRIP(BTICKS) > 12 & STRIP(BLOAN) > 0 THEN AVAIL_LOAN = 0
   RETURN

BANKSCREEN:
   CALL CALC_LIMIT
   ADDRESS FSS
   CALL FSSCLOSE
   CALL FSSINIT
   CALL FSSTITLE 'GALACTIC CENTRAL BANK (' || STRIP(UID) || ')', #PROT
   CALL FSSTEXT 'Ship Credits (Cash):', 4, 3, , #PROT + #GREEN
   CALL FSSTEXT RIGHTADJ(MONEY, 14), 4, 28, , #PROT + #YELLOW
   CALL FSSTEXT 'Galactic Savings (+2%/tick):', 6, 3, , #PROT + #GREEN
   CALL FSSTEXT RIGHTADJ(BSAVINGS, 14), 6, 32, , #PROT + #TURQ
   CALL FSSTEXT 'Outstanding Loan (+8%/tick):', 7, 3, , #PROT + #GREEN
   CALL FSSTEXT RIGHTADJ(BLOAN, 14), 7, 32, , #PROT + #RED
   CALL FSSTEXT 'Available Credit Line:', 8, 3, , #PROT + #GREEN
   CALL FSSTEXT RIGHTADJ(AVAIL_LOAN, 14), 8, 32, , #PROT + #WHITE
   CALL FSSTEXT 'Credit Score (100-850):', 9, 3, , #PROT + #GREEN
   CALL FSSTEXT STRIP(BCREDIT), 9, 32, , #PROT + #YELLOW
   IF STRIP(BLOAN) > 0 & STRIP(BTICKS) > 12 THEN
      CALL FSSTEXT 'ACCOUNT OVERDUE - REPAY LOAN TO RESTORE CREDIT!', 11, 3, , #PROT + #RED + #BLINK
   ELSE IF STRIP(BLOAN) > 0 THEN
      CALL FSSTEXT 'Loan age: ' || STRIP(BTICKS) || ' ticks (overdue after 12 ticks)', 11, 3, , #PROT + #TURQ
   ELSE
      CALL FSSTEXT 'Savings are safe from combat & earn 2% interest each world tick.', 11, 3, , #PROT + #TURQ

   CALL FSSTEXT '1. Deposit to Savings          2. Withdraw from Savings', 14, 3, , #PROT + #WHITE
   CALL FSSTEXT '3. Take Out Loan (8%/tick)     4. Repay Loan', 15, 3, , #PROT + #WHITE
   CALL FSSTEXT 'Select transaction (1-4):', 18, 3, , #PROT + #GREEN
   CALL FSSFIELD 'ZBSEL', 18, 30, 1, #YELLOW + #USCORE, ''

   CALL FSSTEXT '<ENTER> Open Transaction   <PFK04> Pay Off Loan   <PFK03> Return', 22, 3, , #PROT + #PINK
   CALL FSSTEXT LEFT(BMSG, 75), 24, 3, , #PROT + #YELLOW
   BMSG = COPIES(' ', 75)
   CALL FSSCURSOR 'ZBSEL'

   BKEY = FSSREFRESH()
   BSEL = STRIP(FSSFGET('ZBSEL'))
   CALL FSSCLOSE

   SELECT
      WHEN BKEY = #PFK03 THEN BLEAVING = 1
      WHEN BKEY = #PFK04 THEN CALL QUICK_PAYOFF
      WHEN BKEY = #ENTER THEN DO
         IF WORDPOS(BSEL, '1 2 3 4') > 0 THEN
            CALL BANK_TX BSEL
         ELSE IF BSEL <> '' THEN
            BMSG = 'Enter 1 (Deposit), 2 (Withdraw), 3 (Borrow), or 4 (Repay).'
      END
      OTHERWISE NOP
   END
   RETURN

QUICK_PAYOFF:
   IF STRIP(BLOAN) <= 0 THEN DO
      BMSG = 'You have no outstanding loan to pay off.'
      RETURN
   END
   PAY = MIN(STRIP(BLOAN), STRIP(MONEY))
   IF PAY <= 0 THEN DO
      BMSG = 'You have no ship credits to apply toward your loan.'
      RETURN
   END
   MONEY = STRIP(MONEY) - PAY
   BLOAN = STRIP(BLOAN) - PAY
   IF BLOAN = 0 THEN DO
      BTICKS = 0
      BCREDIT = MIN(850, STRIP(BCREDIT) + 25)
      BMSG = 'Loan paid in full! Credit score raised to ' || BCREDIT || '.'
   END
   ELSE
      BMSG = 'Paid ' || PAY || ' credits. Remaining loan: ' || BLOAN || '.'
   CALL UPDATEUSER
   CALL SAVEBANK
   RETURN

BANK_TX:
   ARG TXTYPE
   CALL CALC_LIMIT
   SELECT
      WHEN TXTYPE = 1 THEN DO
         TXTITLE = 'DEPOSIT TO GALACTIC SAVINGS'
         MAXAMT = STRIP(MONEY)
         SHORTC = 'Deposit ALL'
      END
      WHEN TXTYPE = 2 THEN DO
         TXTITLE = 'WITHDRAW FROM GALACTIC SAVINGS'
         MAXAMT = STRIP(BSAVINGS)
         SHORTC = 'Withdraw ALL'
      END
      WHEN TXTYPE = 3 THEN DO
         TXTITLE = 'GALACTIC LOAN APPLICATION (8% / TICK)'
         MAXAMT = AVAIL_LOAN
         SHORTC = 'Borrow MAX'
      END
      OTHERWISE DO
         TXTITLE = 'REPAY GALACTIC LOAN'
         MAXAMT = MIN(STRIP(BLOAN), STRIP(MONEY))
         SHORTC = 'Pay MAX'
      END
   END

   IF MAXAMT <= 0 THEN DO
      SELECT
         WHEN TXTYPE = 1 THEN BMSG = 'You have no ship credits to deposit.'
         WHEN TXTYPE = 2 THEN BMSG = 'Your Galactic Savings balance is 0.'
         WHEN TXTYPE = 3 THEN BMSG = 'No credit available (repay existing loan first).'
         OTHERWISE BMSG = 'Nothing to repay (either no loan or no ship credits).'
      END
      RETURN
   END

   TMSG = COPIES(' ', 75)
   DO FOREVER
      ADDRESS FSS
      CALL FSSINIT
      CALL FSSTITLE TXTITLE, #PROT
      CALL FSSTEXT 'Ship Credits:   ' || STRIP(MONEY), 4, 3, , #PROT + #YELLOW
      CALL FSSTEXT 'Savings:        ' || STRIP(BSAVINGS), 5, 3, , #PROT + #TURQ
      CALL FSSTEXT 'Current Loan:   ' || STRIP(BLOAN), 6, 3, , #PROT + #RED
      CALL FSSTEXT 'Maximum Amount: ' || MAXAMT, 8, 3, , #PROT + #WHITE
      CALL FSSTEXT 'Amount:', 11, 3, , #PROT + #GREEN
      CALL FSSFIELD 'ZBAMT', 11, 14, 12, #YELLOW + #USCORE, MAXAMT || ' '
      CALL FSSTEXT '<ENTER> Confirm   <PFK04> ' || SHORTC || '   <PFK03> Cancel', 22, 3, , #PROT + #PINK
      CALL FSSTEXT LEFT(TMSG, 75), 24, 3, , #PROT + #RED
      TMSG = COPIES(' ', 75)
      CALL FSSCURSOR 'ZBAMT'

      TK = FSSREFRESH()
      AMT = STRIP(FSSFGET('ZBAMT'))
      CALL FSSCLOSE

      IF TK = #PFK03 THEN RETURN
      IF TK = #PFK04 THEN AMT = MAXAMT
      ELSE IF TK <> #ENTER THEN ITERATE

      IF \DATATYPE(AMT, 'W') | AMT <= 0 | AMT > MAXAMT THEN DO
         TMSG = 'Enter a whole number between 1 and ' || MAXAMT || '.'
         ITERATE
      END

      SELECT
         WHEN TXTYPE = 1 THEN DO
            MONEY = STRIP(MONEY) - AMT
            BSAVINGS = STRIP(BSAVINGS) + AMT
            BMSG = 'Deposited ' || AMT || ' credits to Galactic Savings.'
         END
         WHEN TXTYPE = 2 THEN DO
            BSAVINGS = STRIP(BSAVINGS) - AMT
            MONEY = STRIP(MONEY) + AMT
            BMSG = 'Withdrew ' || AMT || ' credits to your ship.'
         END
         WHEN TXTYPE = 3 THEN DO
            IF STRIP(BLOAN) = 0 THEN BTICKS = 0
            BLOAN = STRIP(BLOAN) + AMT
            MONEY = STRIP(MONEY) + AMT
            BMSG = 'Borrowed ' || AMT || ' credits at 8%/tick. Spend wisely!'
         END
         OTHERWISE DO
            MONEY = STRIP(MONEY) - AMT
            BLOAN = STRIP(BLOAN) - AMT
            IF BLOAN = 0 THEN DO
               BTICKS = 0
               BCREDIT = MIN(850, STRIP(BCREDIT) + 25)
               BMSG = 'Loan paid in full! Credit score raised to ' || BCREDIT || '.'
            END
            ELSE
               BMSG = 'Repaid ' || AMT || ' credits. Balance: ' || BLOAN || '.'
         END
      END
      CALL UPDATEUSER
      CALL SAVEBANK
      RETURN
   END
   RETURN

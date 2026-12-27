/* REXX */
/* ================================================================ */
/* TRBANK - GALACTIC CENTRAL BANK FOR z/OS 3.1 (Db2 13 / ISPF)      */
/* ================================================================ */
ARG UID
UID = STRIP(UID)

CALL LOAD_BANK
ZMSG = ''
DO FOREVER
  BMAXL = MAX(0, (BCRED * 100) - BLOAN)
  SMONEY = MONEY
  ZSEL = '' ; ZAMT = ''
  ADDRESS DSNREXX "EXECSQL COMMIT"
  ADDRESS ISPEXEC "DISPLAY PANEL(TRBANK)"
  IF RC >= 8 | MYPF = 'PF03' THEN RETURN 0
  ZSEL = STRIP(ZSEL) ; ZAMT = STRIP(ZAMT)

  SELECT
    WHEN ZSEL = '1' THEN DO
      IF \DATATYPE(ZAMT,'W') | ZAMT <= 0 | ZAMT > MONEY THEN
        ZMSG = 'Enter deposit between 1 and' MONEY'.'
      ELSE DO
        MONEY = MONEY - ZAMT ; BSAV = BSAV + ZAMT
        CALL SAVE_BANK ; ZMSG = 'Deposited' ZAMT 'credits to savings.'
      END
    END
    WHEN ZSEL = '2' THEN DO
      IF \DATATYPE(ZAMT,'W') | ZAMT <= 0 | ZAMT > BSAV THEN
        ZMSG = 'Enter withdrawal between 1 and' BSAV'.'
      ELSE DO
        BSAV = BSAV - ZAMT ; MONEY = MONEY + ZAMT
        CALL SAVE_BANK ; ZMSG = 'Withdrew' ZAMT 'credits from savings.'
      END
    END
    WHEN ZSEL = '3' THEN DO
      IF BTICK > 12 THEN
        ZMSG = 'Credit frozen (loan > 12 ticks overdue)!'
      ELSE IF \DATATYPE(ZAMT,'W') | ZAMT <= 0 | ZAMT > BMAXL THEN
        ZMSG = 'Max borrowable is' BMAXL 'credits.'
      ELSE DO
        BLOAN = BLOAN + ZAMT ; MONEY = MONEY + ZAMT
        CALL SAVE_BANK ; ZMSG = 'Borrowed' ZAMT 'credits (+8%/tick).'
      END
    END
    WHEN ZSEL = '4' THEN DO
      IF BLOAN <= 0 THEN DO ; ZMSG = 'You have no active loan.' ; ITERATE ; END
      IF ZAMT = '' THEN PAY = MIN(MONEY, BLOAN) ; ELSE PAY = ZAMT
      IF \DATATYPE(PAY,'W') | PAY <= 0 | PAY > MONEY THEN
        ZMSG = 'Enter payoff between 1 and' MIN(MONEY, BLOAN)'.'
      ELSE DO
        PAY = MIN(PAY, BLOAN) ; MONEY = MONEY - PAY ; BLOAN = BLOAN - PAY
        IF BLOAN = 0 THEN DO
          BTICK = 0 ; BCRED = MIN(850, BCRED + 25)
          ZMSG = 'Loan PAID IN FULL! Credit score raised to' BCRED'!'
        END
        ELSE ZMSG = 'Paid' PAY 'credits toward loan.'
        CALL SAVE_BANK
      END
    END
    OTHERWISE IF ZSEL <> '' THEN ZMSG = 'Enter option 1 to 4.'
  END
END

LOAD_BANK:
  /* Single LEFT JOIN loads both player credits & bank state in 1 SQL! */
  SQL = "SELECT P.MONEY,COALESCE(B.SAVINGS,-1),COALESCE(B.LOAN,0)," ,
    "COALESCE(B.CREDIT_SCR,650),COALESCE(B.LOAN_TICKS,0)" ,
    "FROM TRADER.PLAYERS P LEFT JOIN TRADER.BANKS B ON P.USERID=B.USERID" ,
    "WHERE P.USERID='"UID"'"
  ADDRESS DSNREXX "EXECSQL PREPARE S1 FROM :SQL"
  ADDRESS DSNREXX "EXECSQL DECLARE C1 CURSOR FOR S1"
  ADDRESS DSNREXX "EXECSQL OPEN C1"
  ADDRESS DSNREXX "EXECSQL FETCH C1 INTO :MONEY,:BSAV,:BLOAN,:BCRED,:BTICK"
  ADDRESS DSNREXX "EXECSQL CLOSE C1"
  IF BSAV < 0 THEN DO
    BSAV = 0 ; BLOAN = 0 ; BCRED = 650 ; BTICK = 0
    SQL = "INSERT INTO TRADER.BANKS VALUES ('"UID"',0,0,650,0)"
    ADDRESS DSNREXX "EXECSQL EXECUTE IMMEDIATE :SQL"
    ADDRESS DSNREXX "EXECSQL COMMIT"
  END
  RETURN

SAVE_BANK:
  SQL = "UPDATE TRADER.PLAYERS SET MONEY="MONEY" WHERE USERID='"UID"'"
  ADDRESS DSNREXX "EXECSQL EXECUTE IMMEDIATE :SQL"
  SQL = "UPDATE TRADER.BANKS SET SAVINGS="BSAV",LOAN="BLOAN"," ,
    "CREDIT_SCR="BCRED",LOAN_TICKS="BTICK" WHERE USERID='"UID"'"
  ADDRESS DSNREXX "EXECSQL EXECUTE IMMEDIATE :SQL"
  ADDRESS DSNREXX "EXECSQL COMMIT"
  RETURN

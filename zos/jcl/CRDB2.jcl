//TRDRDDL  JOB (ACCT),'CREATE TRADER DB2',CLASS=A,MSGCLASS=X,
//             NOTIFY=&SYSUID
//* ===================================================================
//* Create TRDRDB database and TRADER.* tables on Db2 13 (DBD1)
//* Adjust DB2V13.* library HLQ or PLAN(DSNTEP13) if needed on your ADCD.
//* ===================================================================
//DDL      EXEC PGM=IKJEFT01,DYNAMNBR=20
//STEPLIB  DD DISP=SHR,DSN=DB2V13.SDSNLOAD
//         DD DISP=SHR,DSN=DB2V13.RUNLIB.LOAD
//SYSTSPRT DD SYSOUT=*
//SYSPRINT DD SYSOUT=*
//SYSUDUMP DD SYSOUT=*
//SYSTSIN  DD *
  DSN SYSTEM(DBD1)
  RUN PROGRAM(DSNTEP2) PLAN(DSNTEP13) -
      LIB('DB2V13.RUNLIB.LOAD')
  END
/*
//SYSIN    DD DISP=SHR,DSN=TRADER.DDL(TRADER)

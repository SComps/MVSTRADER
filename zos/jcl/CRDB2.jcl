//TRDRDDL  JOB (ACCT),'CREATE TRADER DB2',CLASS=A,MSGCLASS=A,
//             NOTIFY=&SYSUID
//* ===================================================================
//* Create TRDRDB database and TRADER.* tables on Db2 13 (DBD1)
//* Uses DSNREXX directly (no DSNTEP2 / RUNLIB.LOAD dependency!).
//* ===================================================================
//DDL      EXEC PGM=IKJEFT01,DYNAMNBR=20
//STEPLIB  DD DISP=SHR,DSN=DB2V13.SDSNLOAD
//SYSEXEC  DD DISP=SHR,DSN=TRADER.EXEC
//SYSTSPRT DD SYSOUT=*
//SYSTSIN  DD *
  EXEC 'TRADER.EXEC(CRDB2)' 'DBD1 TRADER.DDL(TRADER)' EXEC
/*

//TRDRBANG JOB (ACCT),'TRADER BIG BANG',CLASS=A,MSGCLASS=A,
//             NOTIFY=&SYSUID,REGION=0M,TIME=1440
//* ===================================================================
//* Populate TRADER.* Db2 tables (122,500 sectors, Sol, Cabal, NPCs)
//* ===================================================================
//BIGBANG  EXEC PGM=IKJEFT01,DYNAMNBR=20
//STEPLIB  DD DISP=SHR,DSN=DB2V13.SDSNLOAD
//SYSEXEC  DD DISP=SHR,DSN=TRADER.EXEC
//SYSTSPRT DD SYSOUT=*
//SYSTSIN  DD *
  EXEC 'TRADER.EXEC(UNIINIT)' 'DBD1' EXEC
/*

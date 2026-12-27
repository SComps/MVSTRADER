//TRDRTICK JOB (ACCT),'TRADER WORLD TICK',CLASS=A,MSGCLASS=A,
//             NOTIFY=&SYSUID
//* ===================================================================
//* Run one MVS Trader world simulation tick against Db2 (DBD1).
//* Schedule hourly/nightly via JES2, USS cron, or Db2 Admin Scheduler.
//* ===================================================================
//TICK     EXEC PGM=IKJEFT01,DYNAMNBR=20
//STEPLIB  DD DISP=SHR,DSN=DB2V13.SDSNLOAD
//SYSEXEC  DD DISP=SHR,DSN=TRADER.EXEC
//SYSTSPRT DD SYSOUT=*
//SYSTSIN  DD *
  EXEC 'TRADER.EXEC(TRDRTICK)' 'DBD1' EXEC
/*

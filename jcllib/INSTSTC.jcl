//INSTSTC  JOB (0),'INSTALL TRDRTICK STC',CLASS=A,MSGCLASS=A,
//             USER=HERC01,PASSWORD=CUL8TR
//* -----------------------------------------------------------------
//* COPY TRDRTICK STC PROC INTO SYS2.PROCLIB
//* -----------------------------------------------------------------
//STEP1    EXEC PGM=IEBGENER
//SYSUT1   DD   DISP=SHR,DSN=TRADER.JCLLIB(TRDRTICK)
//SYSUT2   DD   DISP=SHR,DSN=SYS2.PROCLIB(TRDRTICK)
//SYSIN    DD   DUMMY
//SYSPRINT DD   SYSOUT=*
//

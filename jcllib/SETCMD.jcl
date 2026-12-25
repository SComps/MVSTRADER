//SETCMD JOB (0),CLASS=A,MSGLEVEL=(1,1),MSGCLASS=X                      00000100
//STEP1  EXEC PGM=IEBGENER                                              00000200
//SYSUT1 DD   DISP=SHR,DSN=TRADER.CMDPROC(TRADER)                       00000300
//SYSUT2 DD   DISP=SHR,DSN=SYS2.CMDPROC(TRADER)                         00000402
//SYSIN  DD DUMMY                                                       00000500
//SYSPRINT DD SYSOUT=*                                                  00000601

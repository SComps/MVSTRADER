//INSTPANL JOB (0),'INSTALL GAMES PANEL',CLASS=A,MSGCLASS=A,
//             USER=HERC01,PASSWORD=CUL8TR
//* -----------------------------------------------------------------
//* INSTALL ISPF GAMES PANEL SYSTEM-WIDE INTO SYS2.ISP.PLIB(GAMES)
//* (ALL TSO USERS CAN LAUNCH IT WITHOUT TOUCHING ISR@PRIM)
//* -----------------------------------------------------------------
//STEP1    EXEC PGM=IEBGENER
//SYSPRINT DD   SYSOUT=*
//SYSIN    DD   DUMMY
//SYSUT2   DD   DISP=SHR,DSN=SYS2.ISP.PLIB(GAMES)
//SYSUT1   DD   DATA,DLM=@@
)ATTR DEFAULT(%+_)
  % TYPE(TEXT)  INTENS(HIGH) COLOR(WHITE)
  + TYPE(TEXT)  INTENS(LOW)  COLOR(TURQ)
  _ TYPE(INPUT) INTENS(HIGH) COLOR(YELLOW) CAPS(ON)
  $ TYPE(TEXT)  INTENS(HIGH) COLOR(GREEN)
)BODY
%-------------------------  MVS 3.8J GAMES MENU  -------------------------------
%OPTION  ===>_ZCMD                                                             +
+
$   Player Userid ===>_GUSER   + (Auto-filled with &ZUSER; overtype to change)
+
%   1 +MVS TRADER     - Space Trading & Strategy Game (BREXX/370 + VSAM)
+
+
+
+
%   X +EXIT           - Return to previous menu
+
+
+
+
+
+
+
+
+
+
+
+Enter option%1+to launch MVS Trader, or press%PF3+to exit.
)INIT
  .CURSOR = ZCMD
  &GUSER = &ZUSER
)PROC
  VER (&GUSER,NB,NAME)
  &ZSEL = TRANS( TRUNC (&ZCMD,'.')
                 1,'CMD(TRADER &GUSER)'
               ' ',' '
               'X','EXIT'
                 *,'?' )
)END
@@
//

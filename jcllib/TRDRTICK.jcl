//TRDRTICK PROC MODE=EVERY,VAL=60
//* -----------------------------------------------------------------
//* MVS TRADER WORLD SIMULATION STARTED TASK (SYS2.PROCLIB)
//* START:  S TRDRTICK                    (hourly default)
//*         S TRDRTICK,MODE=EVERY,VAL=240 (every 4 hours)
//*         S TRDRTICK,MODE=AT,VAL=0200   (nightly at 02:00)
//*         S TRDRTICK,MODE=ONCE          (one-shot tick)
//* STOP :  P TRDRTICK
//* -----------------------------------------------------------------
//TICK     EXEC PGM=BREXX,PARM='RXRUN &MODE &VAL',REGION=8192K
//RXRUN    DD   DSN=TRADER.SOURCE(TRDRTICK),DISP=SHR
//RXLIB    DD   DSN=BREXX.RXLIB,DISP=SHR
//UNISET   DD   DSN=TRADER.UNIVERSE,DISP=SHR
//STDIN    DD   DUMMY
//STDOUT   DD   SYSOUT=*
//STDERR   DD   SYSOUT=*

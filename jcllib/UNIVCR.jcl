//TRUNIVER JOB CLASS=A,MSGCLASS=H,REGION=8192K,
// USER=HERC01,PASSWORD=CUL8TR
//* -----------------------------------------------------------------
//* CREATE AND SEED TRADER.UNIVERSE VSAM KSDS
//* -----------------------------------------------------------------
//STEP1    EXEC PGM=IDCAMS,REGION=512K
//SYSPRINT DD  SYSOUT=*
//FIRSTREC DD  *
0000000000NULL RECORD
/*
//SYSIN    DD  *
  DELETE 'TRADER.UNIVERSE'
  SET MAXCC = 0
  DEFINE CLUSTER                             -
      ( NAME('TRADER.UNIVERSE') INDEXED      -
           RECSZ(256 256) KEYS(20 0)         -
           FREESPACE(15 15)                  -
           VOLUMES(WORK02)                   -
           SHAREOPTIONS(2 3) UNIQUE          -
      )                                      -
      DATA (NAME('TRADER.UNIVERSE.DATA')     -
           CYLINDERS(200 40)                 -
           CISZ(4096)                        -
      )                                      -
      INDEX (NAME('TRADER.UNIVERSE.INDEX')   -
           CYLINDERS(5 2)                    -
           CISZ(4096)                        -
      )
  REPRO INFILE(FIRSTREC) ODS('TRADER.UNIVERSE')
/*
//

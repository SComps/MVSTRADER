//TRDRALOC JOB (ACCT),'ALLOC ZOS TRADER',CLASS=A,MSGCLASS=X,
//             NOTIFY=&SYSUID
//* ===================================================================
//* Allocate PDSE libraries for MVS Trader (z/OS 3.1 ISPF + Db2)
//* Change TRADER HLQ if you prefer another high-level qualifier.
//* ===================================================================
//ALLOC    EXEC PGM=IEFBR14
//EXEC     DD DSN=TRADER.EXEC,DISP=(NEW,CATLG,DELETE),
//            SPACE=(TRK,(30,10)),DSNTYPE=LIBRARY,
//            DCB=(DSORG=PO,RECFM=FB,LRECL=80,BLKSIZE=27920)
//PANELS   DD DSN=TRADER.ISPPLIB,DISP=(NEW,CATLG,DELETE),
//            SPACE=(TRK,(20,10)),DSNTYPE=LIBRARY,
//            DCB=(DSORG=PO,RECFM=FB,LRECL=80,BLKSIZE=27920)
//JCLLIB   DD DSN=TRADER.JCLLIB,DISP=(NEW,CATLG,DELETE),
//            SPACE=(TRK,(10,5)),DSNTYPE=LIBRARY,
//            DCB=(DSORG=PO,RECFM=FB,LRECL=80,BLKSIZE=27920)
//DDL      DD DSN=TRADER.DDL,DISP=(NEW,CATLG,DELETE),
//            SPACE=(TRK,(5,5)),DSNTYPE=LIBRARY,
//            DCB=(DSORG=PO,RECFM=FB,LRECL=80,BLKSIZE=27920)

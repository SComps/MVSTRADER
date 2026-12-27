/* REXX */
/* ================================================================ */
/* TRDRGO - One-command launcher for MVS Trader (z/OS 3.1)          */
/* Install as USER.CLIST(TRADER) (or your SYSPROC library) to run   */
/* TRADER directly from TSO READY or any ISPF screen!               */
/* ================================================================ */
ARG PARM
HLQ = 'TRADER'

ADDRESS TSO "ALTLIB ACTIVATE APPLICATION(EXEC) DATASET('"HLQ".EXEC')"
IF SYSVAR('SYSISPF') = 'ACTIVE' THEN
  ADDRESS ISPEXEC "SELECT CMD(%TRADER" PARM") NEWAPPL(TRDR) PASSLIB"
ELSE
  ADDRESS TSO "ISPSTART CMD(%TRADER" PARM") NEWAPPL(TRDR)"
ADDRESS TSO "ALTLIB DEACTIVATE APPLICATION(EXEC)"
EXIT 0

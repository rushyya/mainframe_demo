//JCLJOB01 JOB (ACCTNO),'POLICY EXTRACT',
//         CLASS=A,
//         MSGCLASS=X,
//         MSGLEVEL=(1,1),
//         NOTIFY=&SYSUID,
//         REGION=0M
//*
//****************************************************************
//* JOB   : JCLJOB01
//* DESC  : Daily policy extract - calls PROCPOL1, which runs
//*         PGMPOL01 to build the fixed width policy extract
//*         file from POLICY_MASTER / PROCESS_CONTROL.
//****************************************************************
//STEP1    EXEC PROCPOL1
//

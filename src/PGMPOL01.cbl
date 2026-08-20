       IDENTIFICATION DIVISION.
       PROGRAM-ID. PGMPOL01.
       AUTHOR. RUSHI.
      ******************************************************************
      * PROGRAM     : PGMPOL01
      * PURPOSE     : Reads POLICY_MASTER joined to the latest event
      *               per policy on PROCESS_CONTROL (EVENT_TIMESTAMP is
      *               the unique/tie-break key) and writes one fixed
      *               width record per policy to OUTFILE.
      * CALLED BY   : PROCPOL1 (PROC) via JCLJOB01 (JOB)
      ******************************************************************

       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OUTFILE ASSIGN TO OUTFILE
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-OUTFILE-STATUS.

       DATA DIVISION.
       FILE SECTION.
       FD  OUTFILE
           RECORDING MODE IS F
           BLOCK CONTAINS 0 RECORDS
           RECORD CONTAINS 115 CHARACTERS.
       01  OUTFILE-RECORD              PIC X(115).

       WORKING-STORAGE SECTION.
           EXEC SQL INCLUDE SQLCA END-EXEC.

           COPY POLHVAR.
           COPY POLREC.

       01  WS-FILE-STATUSES.
           05  WS-OUTFILE-STATUS       PIC XX             VALUE SPACES.

       01  WS-FLAGS.
           05  WS-EOF-SW               PIC X(01)          VALUE 'N'.
               88  WS-EOF                                 VALUE 'Y'.
           05  WS-SQLCODE-DISP         PIC S9(9)          VALUE ZERO.

       01  WS-COUNTERS.
           05  WS-READ-CNT             PIC 9(9)           VALUE ZERO.
           05  WS-WRITE-CNT            PIC 9(9)           VALUE ZERO.

       01  WS-MESSAGES.
           05  WS-MSG-OPEN             PIC X(40)
               VALUE 'PGMPOL01 - CURSOR OPEN FAILED'.
           05  WS-MSG-FETCH            PIC X(40)
               VALUE 'PGMPOL01 - CURSOR FETCH FAILED'.
           05  WS-MSG-OPEN-FILE        PIC X(40)
               VALUE 'PGMPOL01 - OUTFILE OPEN FAILED'.
           05  WS-MSG-WRITE-FILE       PIC X(40)
               VALUE 'PGMPOL01 - OUTFILE WRITE FAILED'.

      ******************************************************************
      * CURSOR: For every policy, join to the ONE process_control row
      * with the highest EVENT_TIMESTAMP (the unique tie-break field;
      * POLICY_NO alone can repeat in PROCESS_CONTROL).
      ******************************************************************
           EXEC SQL
               DECLARE POLCUR CURSOR FOR
               SELECT PM.POLICY_NO,
                      PM.POLICY_HOLDER_NAME,
                      PM.POLICY_TYPE,
                      PM.PREMIUM_AMOUNT,
                      CHAR(PM.START_DATE),
                      PM.STATUS,
                      CHAR(PC.EVENT_DATE),
                      CHAR(PC.EVENT_TIMESTAMP),
                      PC.EVENT_TYPE,
                      PC.EVENT_STATUS
                 FROM MYCO.POLICY_MASTER PM
                INNER JOIN MYCO.PROCESS_CONTROL PC
                       ON PC.POLICY_NO = PM.POLICY_NO
                      AND PC.EVENT_TIMESTAMP =
                          (SELECT MAX(PC2.EVENT_TIMESTAMP)
                             FROM MYCO.PROCESS_CONTROL PC2
                            WHERE PC2.POLICY_NO = PM.POLICY_NO)
                ORDER BY PM.POLICY_NO
           END-EXEC.

       PROCEDURE DIVISION.

       0000-MAINLINE.
           PERFORM 1000-INITIALIZE
           PERFORM 2000-PROCESS-POLICIES
               UNTIL WS-EOF
           PERFORM 3000-TERMINATE
           GOBACK.

       1000-INITIALIZE.
           OPEN OUTPUT OUTFILE
           IF WS-OUTFILE-STATUS NOT = '00'
               DISPLAY WS-MSG-OPEN-FILE
               DISPLAY 'FILE STATUS: ' WS-OUTFILE-STATUS
               MOVE 12 TO RETURN-CODE
               GOBACK
           END-IF

           EXEC SQL
               OPEN POLCUR
           END-EXEC

           IF SQLCODE NOT = 0
               DISPLAY WS-MSG-OPEN
               MOVE SQLCODE TO WS-SQLCODE-DISP
               DISPLAY 'SQLCODE: ' WS-SQLCODE-DISP
               MOVE 12 TO RETURN-CODE
               GOBACK
           END-IF

           PERFORM 2100-FETCH-NEXT.

       2000-PROCESS-POLICIES.
           ADD 1 TO WS-READ-CNT
           PERFORM 2200-BUILD-OUTPUT-RECORD
           PERFORM 2300-WRITE-OUTPUT-RECORD
           PERFORM 2100-FETCH-NEXT.

       2100-FETCH-NEXT.
           EXEC SQL
               FETCH POLCUR
               INTO :HV-POLICY-NO,
                    :HV-POLICY-HOLDER-NAME,
                    :HV-POLICY-TYPE,
                    :HV-PREMIUM-AMOUNT,
                    :HV-START-DATE,
                    :HV-STATUS,
                    :HV-EVENT-DATE,
                    :HV-EVENT-TIMESTAMP,
                    :HV-EVENT-TYPE,
                    :HV-EVENT-STATUS
           END-EXEC

           EVALUATE SQLCODE
               WHEN 0
                   CONTINUE
               WHEN 100
                   SET WS-EOF TO TRUE
               WHEN OTHER
                   DISPLAY WS-MSG-FETCH
                   MOVE SQLCODE TO WS-SQLCODE-DISP
                   DISPLAY 'SQLCODE: ' WS-SQLCODE-DISP
                   MOVE 12 TO RETURN-CODE
                   PERFORM 3000-TERMINATE
                   GOBACK
           END-EVALUATE.

       2200-BUILD-OUTPUT-RECORD.
           MOVE SPACES               TO WS-OUTPUT-RECORD
           MOVE HV-POLICY-NO          TO OUT-POLICY-NO
           MOVE HV-POLICY-HOLDER-NAME TO OUT-POLICY-HOLDER-NAME
           MOVE HV-POLICY-TYPE        TO OUT-POLICY-TYPE
           MOVE HV-PREMIUM-AMOUNT     TO OUT-PREMIUM-AMOUNT
           MOVE HV-START-DATE        TO OUT-START-DATE
           MOVE HV-STATUS             TO OUT-STATUS
           MOVE HV-EVENT-DATE         TO OUT-EVENT-DATE
           MOVE HV-EVENT-TIMESTAMP    TO OUT-EVENT-TIMESTAMP
           MOVE HV-EVENT-TYPE         TO OUT-EVENT-TYPE
           MOVE HV-EVENT-STATUS       TO OUT-EVENT-STATUS.

       2300-WRITE-OUTPUT-RECORD.
           WRITE OUTFILE-RECORD FROM WS-OUTPUT-RECORD
           IF WS-OUTFILE-STATUS NOT = '00'
               DISPLAY WS-MSG-WRITE-FILE
               DISPLAY 'FILE STATUS: ' WS-OUTFILE-STATUS
               MOVE 12 TO RETURN-CODE
               PERFORM 3000-TERMINATE
               GOBACK
           END-IF
           ADD 1 TO WS-WRITE-CNT.

       3000-TERMINATE.
           EXEC SQL
               CLOSE POLCUR
           END-EXEC

           IF WS-OUTFILE-STATUS = '00' OR WS-OUTFILE-STATUS = SPACES
               CLOSE OUTFILE
           END-IF

           DISPLAY 'PGMPOL01 - POLICIES READ  : ' WS-READ-CNT
           DISPLAY 'PGMPOL01 - RECORDS WRITTEN: ' WS-WRITE-CNT.

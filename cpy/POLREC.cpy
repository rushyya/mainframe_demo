      ******************************************************************
      * COPYBOOK   : POLREC
      * PURPOSE    : Fixed-width output record layout for the policy
      *              extract file. One occurrence of this record is
      *              written per policy on the output file.
      * REC LENGTH : 115 bytes
      ******************************************************************
       01  WS-OUTPUT-RECORD.
           05  OUT-POLICY-NO           PIC X(10).
           05  OUT-POLICY-HOLDER-NAME  PIC X(30).
           05  OUT-POLICY-TYPE         PIC X(04).
           05  OUT-PREMIUM-AMOUNT      PIC 9(7)V99.
           05  OUT-START-DATE         PIC X(10).
      *                                    ->  format YYYY-MM-DD
           05  OUT-STATUS              PIC X(01).
           05  OUT-EVENT-DATE          PIC X(10).
      *                                    ->  format YYYY-MM-DD
           05  OUT-EVENT-TIMESTAMP     PIC X(26).
      *                                    ->  format YYYY-MM-DD-HH.MM.SS.NNNNNN
           05  OUT-EVENT-TYPE          PIC X(04).
           05  OUT-EVENT-STATUS        PIC X(01).
           05  FILLER                  PIC X(10).

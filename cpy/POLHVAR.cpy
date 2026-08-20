      ******************************************************************
      * COPYBOOK   : POLHVAR
      * PURPOSE    : Host variables for the cursor that joins
      *              POLICY_MASTER and PROCESS_CONTROL.
      ******************************************************************
       01  WS-HOST-VARS.
           05  HV-POLICY-NO            PIC X(10).
           05  HV-POLICY-HOLDER-NAME   PIC X(30).
           05  HV-POLICY-TYPE          PIC X(04).
           05  HV-PREMIUM-AMOUNT       PIC S9(7)V99 COMP-3.
           05  HV-START-DATE           PIC X(10).
           05  HV-STATUS               PIC X(01).
           05  HV-EVENT-DATE           PIC X(10).
           05  HV-EVENT-TIMESTAMP      PIC X(26).
           05  HV-EVENT-TYPE           PIC X(04).
           05  HV-EVENT-STATUS         PIC X(01).

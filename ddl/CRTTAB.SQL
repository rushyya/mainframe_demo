------------------------------------------------------------------
* DDL: POLICY_MASTER and PROCESS_CONTROL
* Used as reference / for setting up a test DB2 environment
------------------------------------------------------------------

CREATE TABLE MYCO.POLICY_MASTER
  (POLICY_NO           CHAR(10)       NOT NULL,
   POLICY_HOLDER_NAME   VARCHAR(30)    NOT NULL,
   POLICY_TYPE          CHAR(4)        NOT NULL,
   PREMIUM_AMOUNT       DECIMAL(9,2)   NOT NULL,
   START_DATE           DATE           NOT NULL,
   STATUS               CHAR(1)        NOT NULL,
   PRIMARY KEY (POLICY_NO)
  )
  IN DBPOLXTR.TSPOLMST;

CREATE TABLE MYCO.PROCESS_CONTROL
  (POLICY_NO           CHAR(10)       NOT NULL,
   EVENT_DATE           DATE           NOT NULL,
   EVENT_TIMESTAMP       TIMESTAMP      NOT NULL,
   EVENT_TYPE            CHAR(4)        NOT NULL,
   EVENT_STATUS          CHAR(1)        NOT NULL,
   PRIMARY KEY (POLICY_NO, EVENT_TIMESTAMP)
  )
  IN DBPOLXTR.TSPRCCTL;

CREATE INDEX MYCO.IX_PRCCTL_POL ON MYCO.PROCESS_CONTROL (POLICY_NO);

------------------------------------------------------------------
* Sample data (optional, for testing)
------------------------------------------------------------------
INSERT INTO MYCO.POLICY_MASTER VALUES
  ('POL0000001','RUSHI SHARMA               ','LIFE','15000.00','2022-01-15','A');
INSERT INTO MYCO.POLICY_MASTER VALUES
  ('POL0000002','ANITA DESAI                ','AUTO','8500.00 ','2023-03-10','A');

INSERT INTO MYCO.PROCESS_CONTROL VALUES
  ('POL0000001','2026-08-18','2026-08-18-09.12.45.100000','RNEW','C');
INSERT INTO MYCO.PROCESS_CONTROL VALUES
  ('POL0000001','2026-08-19','2026-08-19-14.02.10.500000','RNEW','C');
INSERT INTO MYCO.PROCESS_CONTROL VALUES
  ('POL0000002','2026-08-18','2026-08-18-11.30.00.000000','CLAIM','P');

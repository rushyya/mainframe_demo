# Policy Extract Batch Job

A JOB -> PROC -> PROGRAM batch chain that reads policy data from DB2
and produces a fixed-width extract file.

## Flow

```
JCLJOB01 (JOB)
   └── PROCPOL1 (PROC), STEP010
          └── PGMPOL01 (COBOL program)
                 ├── reads MYCO.POLICY_MASTER
                 ├── reads MYCO.PROCESS_CONTROL
                 └── writes OUTFILE  (DD in PROCPOL1)
```

## Repo layout

| Path                     | Contents                                              |
|---------------------------|--------------------------------------------------------|
| `jcl/JCLJOB01.jcl`         | The JOB card, executes `PROCPOL1`                      |
| `proc/PROCPOL1.proc`       | The cataloged PROC, executes `PGMPOL01`, defines DDs    |
| `src/PGMPOL01.cbl`         | COBOL program: cursor, fetch loop, write logic          |
| `cpy/POLREC.cpy`           | Output record layout (115 bytes, fixed width)           |
| `cpy/POLHVAR.cpy`          | DB2 host variables used by the cursor                   |
| `ddl/CRTTAB.SQL`           | DDL + sample rows for the two source tables             |

## Tables

**MYCO.POLICY_MASTER** — one row per policy
- POLICY_NO (PK), POLICY_HOLDER_NAME, POLICY_TYPE, PREMIUM_AMOUNT, START_DATE, STATUS

**MYCO.PROCESS_CONTROL** — one row per event on a policy (can have several rows per POLICY_NO)
- POLICY_NO, EVENT_DATE, EVENT_TIMESTAMP (PK w/ POLICY_NO), EVENT_TYPE, EVENT_STATUS

## Join / selection logic

A policy can have multiple PROCESS_CONTROL rows. `EVENT_TIMESTAMP` is
the unique tie-break field, so the cursor in `PGMPOL01` joins each
policy to the **single** PROCESS_CONTROL row with the highest
`EVENT_TIMESTAMP` (via a correlated `MAX()` subquery), then pulls
that policy's master data.

## Output record (`POLREC.cpy`) — 115 bytes

| Field                | Pic          | Len |
|-----------------------|--------------|-----|
| OUT-POLICY-NO          | X(10)        | 10  |
| OUT-POLICY-HOLDER-NAME | X(30)        | 30  |
| OUT-POLICY-TYPE        | X(04)        | 4   |
| OUT-PREMIUM-AMOUNT     | 9(7)V99      | 9   |
| OUT-START-DATE         | X(10)        | 10  |
| OUT-STATUS             | X(01)        | 1   |
| OUT-EVENT-DATE         | X(10)        | 10  |
| OUT-EVENT-TIMESTAMP    | X(26)        | 26  |
| OUT-EVENT-TYPE         | X(04)        | 4   |
| OUT-EVENT-STATUS       | X(01)        | 1   |
| FILLER                 | X(10)        | 10  |

## Notes / things you'll likely need to adjust for your shop

- HLQ used throughout is `MYCO.POLXTR` — swap for your shop's standard.
- `PROCPOL1` uses the JES2 system symbol `&LYYMMDD` to date-stamp the
  output dataset — confirm your JES2 setup supports this, or replace
  with a GDG (`+1`) instead.
- `PARM='&PLANNM'` in `STEP010` assumes the DB2 plan name is passed
  as a runtime parm — adjust to however your shop binds/attaches plans.
- No COMMIT is issued since this is read-only; add one if you later
  add updates.

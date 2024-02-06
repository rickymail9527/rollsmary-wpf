# 帳房合併

> Hardware from SH, Data from SE as base

## Components to merge

- Coding
  - C#
    - WPF
    - WCF: Rollsmary & CRM
    - API: BTM
    - Queue
    - SignalR
    - SMSQueue
    - RS App API
  - React
    - SUNERP Client
  - Go Lang
    - SUNERP Server
- Database
  
  > Include Schema, Table, SP, function, View, Sequence, Jobs, Maintenance etc.

  - Rollsmary
  - SUNERP
  - CRM
  - Hbet (by Ricky, mainly Agent)

> The final merged system will run with __NEW__
> - Databases
> - IIS Websites
> - Containers
> - Windows services
> - Ports
> 
> It makes changing back to old system easier.

## Preparation

> __DO NOT__ modify existing resources

- Create a new branch for merging based on SE.
- Create new databases for merging based on SE on the SH Database instance.
- Clone the lastest SH database on the SH Database instance.

## Get Started

### Data Merge

#### High-level concept

First, Data in the __Cloned SH database__ would be processed by prepared SQL script. Keys like `%AgentCodeIn`, `RowID` and others related columns like `%RID%` `%No` would be updated so they won't duplicate or get conflicts while merging to the __New__ SE database.

Next, data in __Cloned SH database__ would be synced to __New__ SE database using __Redgate SQL Data Compare__.

Third, `ReCal` ALL `RowID`, `dbo.mSeq`, Staging Tables like `dbo.mAgentBal`, etc with specific SP.

```mermaid
graph TD
    A[Clone SE DBs to 
    SH DBs Instance] --> 
    B[Clone SH DBs on 
    SH DB Instance]
    B --> C[Run prepared SQL script]
    C -- Key values updated --> D[Sync SH to SE by SQL Data Compare]
    D --> E[Run ReCal SPs]
```

### Implementation

A mapping Table should be created in the SH DataBases to store every single original and new value pair

```mermaid
erDiagram

    MappingTable {
        varchar Database
        varchar TableName
        varchar ColName
        varchar OrgValue
        varchar NewValue        
    }
```

> __ONLY__ SH Database will be modified

> When querying those `%RID`, `%No`, some unwanted columns will be selected too. A Ignore list should be provided manually

#### Example SQL query to find `%RID`, `%No` column which tables have records

```sql
SELECT c.TABLE_CATALOG,
       c.TABLE_SCHEMA,
       c.TABLE_NAME,
       c.COLUMN_NAME,
       sdmvPTNS.row_count AS [RowCount]
FROM [SE-DEV-SQL01].[RollsMary].INFORMATION_SCHEMA.COLUMNS AS c
    INNER JOIN [SE-DEV-SQL01].[RollsMary].INFORMATION_SCHEMA.TABLES AS t
        ON t.TABLE_CATALOG = c.TABLE_CATALOG
           AND t.TABLE_NAME = c.TABLE_NAME
           AND t.TABLE_SCHEMA = c.TABLE_SCHEMA
    INNER JOIN [SE-DEV-SQL01].[RollsMary].sys.dm_db_partition_stats AS sdmvPTNS
        ON OBJECT_ID(c.TABLE_CATALOG + '.' + c.TABLE_SCHEMA + '.' + c.TABLE_NAME) = sdmvPTNS.object_id
WHERE (
          c.COLUMN_NAME LIKE '%RID%'
          OR c.COLUMN_NAME LIKE '%REFNO%'
      )
      AND t.TABLE_TYPE = 'BASE TABLE'
      AND sdmvPTNS.index_id < 2
      AND sdmvPTNS.row_count > 0
ORDER BY c.TABLE_SCHEMA,
         (CASE
              WHEN c.COLUMN_NAME LIKE '%RID%' THEN
                  0
              WHEN c.COLUMN_NAME LIKE '%NO%' THEN
                  1
          END
         ),
         c.TABLE_NAME,
         c.COLUMN_NAME;
```

#### %AgetnCodeIn

Update all `%AgentCodeIn` Column value in SH, where new value comes from SE `dbo.mAgent` with records have the same `wAgentCode` and `wType` as SH

e.g. Both SH and SE have the same `AgentCode` _AA9999_ in `dbo.mAgent`. However, `RowID` and `wAgentCodeIn` are different. These columns will be updated in SH using the value in SE.

> Be awared that only `wType = 'AGENT'` should be mapped

> Columns like `dbo.mAgent.wAllLevelAgentCodeIn` should be Recal afterward

#### RowID, %RID (int/bigint __ONLY__)

A very big int value e.g. `1000000` would be added to the current value.

> Except `dbo.mAgent`

#### %No

A suffix e.g. `(SH)` would be added to the current value. e.g. `ATA2304300001(SH)`. Do not touch 

> Aware of linked `%No`, e.g. `eRollTran.wTranNo`, these type of columns should be handle like a `%RID`

> Do nothing for those already using different prefix. e.g. `eIOUTran.wRefNo`

> Find out those __Mixed use__ column (include both Code _e.g. C000001_ and numeric _e.g. 3300000001_), and handle separately. e.g. `eRollingCentreDtl.wRefNo`

## Useful Resources

[svnserve](https://svn.apache.org/repos/asf/subversion/trunk/notes/windows-service.txt) - Install same Windows Service with different name
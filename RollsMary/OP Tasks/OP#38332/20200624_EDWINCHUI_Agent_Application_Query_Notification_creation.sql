INSERT INTO
dbo.mQueryNotification
(
    wDBName,
    wTableName,
    wStatus,
    wType,
    wQueryName,
    wObserveCmd,
    wAnalyseCmd,
    wLastestUpdateTime,
    wLastRowID,
    wNoticeID,
    wExtraCondition
)
VALUES
(   'SUNERP',            -- wDBName - varchar(50)
    'AgentApplication',            -- wTableName - varchar(50)
    'A',            -- wStatus - char(1)
    'COUNT',            -- wType - varchar(50)
    'CageAgentApplication',            -- wQueryName - varchar(100)
    'SELECT 1 FROM [dbo].[AgentApplication] m',            -- wObserveCmd - varchar(1000)
    'EXEC [spq].[GetCountUpdatedCageAgentApplication]',            -- wAnalyseCmd - varchar(1000)
    GETDATE(), -- wLastestUpdateTime - datetime2(7)
    -1,             -- wLastRowID - bigint
    '',            -- wNoticeID - varchar(100)
    'AND m.RecType IN (''ACCOUNT_APP'', ''CREDIT_APP'', ''SHARE_APP'')'             -- wExtraCondition - varchar(100)
    ),
(   'SUNERP',            -- wDBName - varchar(50)
    'AgentApplication',            -- wTableName - varchar(50)
    'A',            -- wStatus - char(1)
    'COUNT',            -- wType - varchar(50)
    'MemberAgentApplication',            -- wQueryName - varchar(100)
    'SELECT 1 FROM [dbo].[AgentApplication] m',            -- wObserveCmd - varchar(1000)
    'EXEC [spq].[GetCountUpdatedMemberAgentApplication]',            -- wAnalyseCmd - varchar(1000)
    GETDATE(), -- wLastestUpdateTime - datetime2(7)
    -1,             -- wLastRowID - bigint
    '',            -- wNoticeID - varchar(100)
    'AND m.RecType IN (''POINT_APP'')'             -- wExtraCondition - varchar(100)
    ),
(   'SUNERP',            -- wDBName - varchar(50)
    'AgentApplication',            -- wTableName - varchar(50)
    'A',            -- wStatus - char(1)
    'COUNT',            -- wType - varchar(50)
    'CentralCreditAgentApplication',            -- wQueryName - varchar(100)
    'SELECT 1 FROM [dbo].[AgentApplication] m',            -- wObserveCmd - varchar(1000)
    'EXEC [spq].[GetCountUpdatedCentralCreditAgentApplication]',            -- wAnalyseCmd - varchar(1000)
    GETDATE(), -- wLastestUpdateTime - datetime2(7)
    -1,             -- wLastRowID - bigint
    '',            -- wNoticeID - varchar(100)
    'AND m.RecType IN (''PENALTY_APP'', ''RETURNCOMM_APP'')'             -- wExtraCondition - varchar(100)
    ),
(   'SUNERP',            -- wDBName - varchar(50)
    'AgentApplication',            -- wTableName - varchar(50)
    'A',            -- wStatus - char(1)
    'COUNT',            -- wType - varchar(50)
    'AccountAgentApplication',            -- wQueryName - varchar(100)
    'SELECT 1 FROM [dbo].[AgentApplication] m',            -- wObserveCmd - varchar(1000)
    'EXEC [spq].[GetCountUpdatedAccountAgentApplication]',            -- wAnalyseCmd - varchar(1000)
    GETDATE(), -- wLastestUpdateTime - datetime2(7)
    -1,             -- wLastRowID - bigint
    '',            -- wNoticeID - varchar(100)
    'AND m.RecType IN (''SPECIFICCOMM_APP'')'             -- wExtraCondition - varchar(100)
    )

DELETE FROM RollsMary.dbo.mQueryNotification WHERE wQueryName = 'CreditApplication' 
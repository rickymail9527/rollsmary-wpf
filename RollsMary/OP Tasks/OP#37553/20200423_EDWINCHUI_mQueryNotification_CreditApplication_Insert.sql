SELECT * FROM dbo.mQueryNotification WHERE wDBName = 'SUNERP' AND wTableName = 'CreditApplication'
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
    'CreditApplication',            -- wTableName - varchar(50)
    'A',            -- wStatus - char(1)
    'COUNT',            -- wType - varchar(50)
    'CreditApplication',            -- wQueryName - varchar(100)
    'SELECT 1 FROM [dbo].[CreditApplication] m',            -- wObserveCmd - varchar(1000)
    'EXEC [spq].[GetCountUpdatedCreditApplication]',            -- wAnalyseCmd - varchar(1000)
    GETDATE(), -- wLastestUpdateTime - datetime2(7)
    -1,             -- wLastRowID - bigint
    '',            -- wNoticeID - varchar(100)
    ''             -- wExtraCondition - varchar(100)
    )
SELECT * FROM dbo.mQueryNotification WHERE wDBName = 'SUNERP' AND wTableName = 'CreditApplication'

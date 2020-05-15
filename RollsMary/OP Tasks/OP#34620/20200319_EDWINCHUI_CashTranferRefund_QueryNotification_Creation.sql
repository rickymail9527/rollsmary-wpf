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
(   'CRM',            -- wDBName - varchar(50)
    'eCashTransferRefund',            -- wTableName - varchar(50)
    'A',            -- wStatus - char(1)
    'COUNT',            -- wType - varchar(50)
    'CashTransferRefund',            -- wQueryName - varchar(100)
    'SELECT 1 FROM [dbo].[eCashTransferRefund] m',            -- wObserveCmd - varchar(1000)
    'EXEC [spq].[GetCountUpdatedCashTransferRefund]',            -- wAnalyseCmd - varchar(1000)
    GETDATE(), -- wLastestUpdateTime - datetime2(7)
    -1,             -- wLastRowID - bigint
    '',            -- wNoticeID - varchar(100)
    ''             -- wExtraCondition - varchar(100)
    )
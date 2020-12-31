DECLARE @pReturnRID BIGINT;
EXEC spa.GetRowID @pCompNo = 10,
                  @pTableName = 'mChipCurrencyPeriod',
                  @pReturnRID = @pReturnRID OUTPUT

INSERT INTO dbo.mChipCurrencyPeriod
(
    RowID,
    wCompNo,
    wCageCodeIn,
    wChipCode,
    wPeriodCodeIn,
    wFxRate,
    wToCurrCode,
    wYearMth,
    wUpdBy,
    wUpdDt
)
VALUES
(   @pReturnRID,            -- RowID
    10,            -- wCompNo
    '1000000001',           -- wCageCodeIn
    'POKER',           -- wChipCode
    '',           -- wPeriodCodeIn
    1,         -- wFxRate
    'HKD',           -- wToCurrCode
    '',           -- wYearMth
    0,            -- wUpdBy
    SYSDATETIME() -- wUpdDt
    )

----------------------------------------------------------------------------------------

EXEC spa.GetRowID @pCompNo = 10,
                  @pTableName = 'mChip',
                  @pReturnRID = @pReturnRID OUTPUT

INSERT INTO dbo.mChip
(
    RowID,
    wCompNo,
    wCageCodeIn,
    wChipCode,
    wCName,
    wEName,
    wStatus,
    wTerminateDate,
    wUpdBy,
    wUpdDt,
    wCurrCodeRelate,
    wSecretPlayGrpChip,
    wChipType,
    wRollingRounding
)
VALUES
(   @pReturnRID,             -- RowID
    10,             -- wCompNo
    '1000000001',            -- wCageCodeIn
    'POKER',            -- wChipCode
    N'POKER碼',           -- wCName
    N'POKER Chip',           -- wEName
    'A',            -- wStatus
    NULL,     -- wTerminateDate
    1000000000,             -- wUpdBy
    SYSDATETIME(), -- wUpdDt
    'HKD,CNY',            -- wCurrCodeRelate
    '',            -- wSecretPlayGrpChip
    '',            -- wChipType
    1000           -- wRollingRounding
    )

EXEC spa.GetRowID @pCompNo = 90,
                  @pTableName = 'mChip',
                  @pReturnRID = @pReturnRID OUTPUT

INSERT INTO dbo.mChip
(
    RowID,
    wCompNo,
    wCageCodeIn,
    wChipCode,
    wCName,
    wEName,
    wStatus,
    wTerminateDate,
    wUpdBy,
    wUpdDt,
    wCurrCodeRelate,
    wSecretPlayGrpChip,
    wChipType,
    wRollingRounding
)
VALUES
(   @pReturnRID,             -- RowID
    90,             -- wCompNo
    '9000000001',            -- wCageCodeIn
    'POKER',            -- wChipCode
    N'POKER碼',           -- wCName
    N'POKER Chip',           -- wEName
    'A',            -- wStatus
    NULL,     -- wTerminateDate
    1000000000,             -- wUpdBy
    SYSDATETIME(), -- wUpdDt
    'HKD,CNY',            -- wCurrCodeRelate
    '',            -- wSecretPlayGrpChip
    '',            -- wChipType
    1000           -- wRollingRounding
    )
CREATE TABLE [temp].[tmpCheckMthInterestBal] (
    [id]               BIGINT          NULL,
    [transactionDate]  DATETIME        NULL,
    [interestYield]    NUMERIC (18, 4) NULL,
    [interestWithdraw] NUMERIC (18, 4) NULL,
    [expend]           NUMERIC (18, 4) NULL,
    [expendCancel]     NUMERIC (18, 4) NULL,
    [totalDiff]        NUMERIC (18, 4) NULL,
    [balance]          NUMERIC (18, 4) NULL,
    [remark]           NVARCHAR (255)  NULL
) ON [PRIMARY];


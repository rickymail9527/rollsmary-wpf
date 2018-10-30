CREATE TABLE [test].[eChipIntTmp] (
    [RowID]        BIGINT          NOT NULL,
    [wYear]        NVARCHAR (4)    NOT NULL,
    [wMonth]       NVARCHAR (2)    NOT NULL,
    [wUpdateDate]  DATETIME        NOT NULL,
    [wAgentCodeIn] NVARCHAR (18)   NOT NULL,
    [wInterest]    NUMERIC (18, 4) NOT NULL,
    [wNormInterst] NUMERIC (18, 4) NULL,
    [wCurrCode]    NVARCHAR (5)    NULL,
    [wFxRate]      NUMERIC (18, 4) NULL,
    [wUserLineGrp] NVARCHAR (10)   NULL,
    [wIsDividend]  NCHAR (1)       NULL,
    [wLocationGrp] NVARCHAR (15)   NULL
);


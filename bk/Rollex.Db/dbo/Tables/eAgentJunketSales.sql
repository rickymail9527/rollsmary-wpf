CREATE TABLE [dbo].[eAgentJunketSales] (
    [RowID]        BIGINT          NOT NULL,
    [wCompNo]      INT             NOT NULL,
    [wJunketID]    BIGINT          DEFAULT ((0)) NOT NULL,
    [wAgentCodeIn] VARCHAR (14)    NOT NULL,
    [wYearMth]     CHAR (6)        NOT NULL,
    [wRolling]     NUMERIC (22, 4) DEFAULT ((0)) NOT NULL,
    [wWinLoss]     NUMERIC (22, 4) DEFAULT ((0)) NOT NULL,
    [wUpdBy]       BIGINT          NOT NULL,
    [wUpdDt]       DATETIME2 (7)   DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    PRIMARY KEY CLUSTERED ([RowID] ASC)
);


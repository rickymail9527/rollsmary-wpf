CREATE TABLE [dbo].[eCustWinLossDtl] (
    [RowID]               BIGINT          IDENTITY (1, 1) NOT NULL,
    [wCustWinLossTranRID] BIGINT          NOT NULL,
    [wTableCodeIn]        VARCHAR (14)    NULL,
    [wSeatID]             INT             NOT NULL,
    [wCapital]            NUMERIC (18, 4) NULL,
    [wWinLoss]            NUMERIC (18, 4) NULL,
    [wRolling]            NUMERIC (18, 4) NULL,
    [wUpdBy]              BIGINT          NULL,
    [wUpdDt]              DATETIME2 (7)   NULL
);




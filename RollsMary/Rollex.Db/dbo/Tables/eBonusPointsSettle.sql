CREATE TABLE [dbo].[eBonusPointsSettle] (
    [RowID]                BIGINT          NOT NULL,
    [wCompNo]              INT             NOT NULL,
    [wCageCodeIn]          VARCHAR (14)    NOT NULL,
    [wBonusRID]            BIGINT          NULL,
    [wAmount]              NUMERIC (18, 4) NULL,
    [wSettleTranNo]        VARCHAR (15)    NULL,
    [wSettleInstantTranNo] VARCHAR (20)    NULL,
    [wUpdBy]               BIGINT          NULL,
    [wUpdDt]               DATETIME2 (7)   DEFAULT ([dbo].[fnUTC8Now]()) NULL,
    CONSTRAINT [PK_eBonusPointsSettle] PRIMARY KEY NONCLUSTERED ([RowID] ASC)
);








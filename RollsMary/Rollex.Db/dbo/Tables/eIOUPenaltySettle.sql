CREATE TABLE [dbo].[eIOUPenaltySettle] (
    [RowID]                BIGINT          NOT NULL,
    [wCompNo]              INT             NOT NULL,
    [wCageCodeIn]          VARCHAR (14)    NOT NULL,
    [wPenaltyRID]          BIGINT          NULL,
    [wSettleRID]           BIGINT          NULL,
    [wCurrCode]            VARCHAR (3)     NULL,
    [wFxRate]              NUMERIC (12, 6) NULL,
    [wAmount]              NUMERIC (18, 4) NULL,
    [wAmountHKD]           NUMERIC (18, 4) NULL,
    [wType]                VARCHAR (3)     NULL,
    [wUpdBy]               BIGINT          NULL,
    [wUpdDt]               DATETIME2 (7)   NULL,
    [wSettleInstantTranNo] VARCHAR (20)    NULL,
    [wMType]               VARCHAR (10)    NULL,
    [wAmountOrg]           NUMERIC (18, 4) DEFAULT ((0)) NOT NULL,
    CONSTRAINT [PK_eIOUPenaltySettle] PRIMARY KEY CLUSTERED ([RowID] ASC) WITH (DATA_COMPRESSION = PAGE)
);














GO
CREATE NONCLUSTERED INDEX [PI_eIOUPenaltySettle01]
    ON [dbo].[eIOUPenaltySettle]([wPenaltyRID] ASC);


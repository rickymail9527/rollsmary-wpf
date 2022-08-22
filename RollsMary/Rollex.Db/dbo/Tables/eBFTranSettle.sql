CREATE TABLE [dbo].[eBFTranSettle] (
    [RowID]                BIGINT          NOT NULL,
    [wCompNo]              INT             NOT NULL,
    [wCageCodeIn]          VARCHAR (14)    NOT NULL,
    [wBFRID]               BIGINT          NULL,
    [wSettleRID]           BIGINT          NULL,
    [wAmount]              NUMERIC (18, 4) NULL,
    [wUpdBy]               BIGINT          NULL,
    [wUpdDt]               DATETIME2 (7)   CONSTRAINT [DF__eBFTranSe__wUpdD__1E105D02] DEFAULT ([dbo].[fnUTC8Now]()) NULL,
    [wSettleInstantTranNo] VARCHAR (20)    NULL,
    [wCurrCode]            VARCHAR (3)     NULL,
    [wFxRate]              NUMERIC (12, 6) NULL,
    [wAmountHKD]           NUMERIC (18, 4) NULL,
    [wGuid]                VARCHAR (30)    NULL,
    CONSTRAINT [PK_eBFTranSettle] PRIMARY KEY NONCLUSTERED ([RowID] ASC)
);
















GO



GO
CREATE NONCLUSTERED INDEX [IdxNC_eBFTranSettle_02_wBFRID]
    ON [dbo].[eBFTranSettle]([wSettleRID] ASC)
    INCLUDE([wAmount], [wBFRID]);


GO
CREATE CLUSTERED INDEX [IdxC_eBFTranSettle_01_wBFRID]
    ON [dbo].[eBFTranSettle]([wBFRID] ASC);


CREATE TABLE [dbo].[eCashTransferCageDtl]
(
[RowID] [bigint] NOT NULL,
[wCashTranID] [bigint] NOT NULL,
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAmount] [numeric] (18, 4) NOT NULL,
[wCurrCd] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCurrRate] [numeric] (18, 4) NOT NULL,
[wCrtBy] [bigint] NOT NULL,
[wCrtDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL
) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[eCashTransferCageDtl] ADD CONSTRAINT [PK_eCashTransferCageDtl] PRIMARY KEY CLUSTERED  ([RowID]) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[eCashTransferCageDtl] ADD CONSTRAINT [FK_eCashTransferCageDtl_eCashTransfer] FOREIGN KEY ([wCashTranID]) REFERENCES [dbo].[eCashTransfer] ([RowID])
GO

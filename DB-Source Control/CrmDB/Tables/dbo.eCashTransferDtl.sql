CREATE TABLE [dbo].[eCashTransferDtl]
(
[RowID] [bigint] NOT NULL,
[wCashTransferRid] [bigint] NOT NULL,
[wBookingRid] [bigint] NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCrtBy] [bigint] NOT NULL,
[wCrtDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL
) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[eCashTransferDtl] ADD CONSTRAINT [PK_eCashTransferDtl] PRIMARY KEY CLUSTERED  ([RowID]) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[eCashTransferDtl] ADD CONSTRAINT [FK_eCashTransferDtl_eCashTransfer] FOREIGN KEY ([wCashTransferRid]) REFERENCES [dbo].[eCashTransfer] ([RowID])
GO

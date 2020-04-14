CREATE TABLE [dbo].[mItemSerial]
(
[RowID] [bigint] NOT NULL,
[wItemRid] [bigint] NOT NULL,
[wPurchaseRid] [bigint] NOT NULL,
[wSerialNo] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mItemSerial_wStatus] DEFAULT ('A'),
[wCrtDt] [datetime2] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wCrtBy] [bigint] NOT NULL CONSTRAINT [DF_mItemSerial_wCrtBy] DEFAULT ((0)),
[wUpdBy] [bigint] NOT NULL CONSTRAINT [DF_mItemSerial_wUpdBy] DEFAULT ((0))
) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[mItemSerial] ADD CONSTRAINT [PK_mItemSerial] PRIMARY KEY CLUSTERED  ([RowID]) ON [CRM_DATA]
GO

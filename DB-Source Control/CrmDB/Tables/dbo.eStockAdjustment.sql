CREATE TABLE [dbo].[eStockAdjustment]
(
[RowID] [bigint] NOT NULL,
[wWarehouseRid] [bigint] NOT NULL,
[wApprovalByRid] [bigint] NOT NULL,
[wAdjustDt] [datetime2] NOT NULL,
[wRemarks] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAdjustmentStatus] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eStockAdjustment_wStatus] DEFAULT ('A'),
[wCrtDt] [datetime2] NOT NULL,
[wCrtBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL
) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[eStockAdjustment] ADD CONSTRAINT [PK_eStockAdjustment] PRIMARY KEY CLUSTERED  ([RowID]) ON [CRM_DATA]
GO

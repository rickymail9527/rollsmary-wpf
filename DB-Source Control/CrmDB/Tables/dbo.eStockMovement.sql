CREATE TABLE [dbo].[eStockMovement]
(
[RowID] [bigint] NOT NULL,
[wOutWarehouseRid] [bigint] NOT NULL,
[wOutUsrRid] [bigint] NOT NULL,
[wOutDt] [datetime2] NOT NULL,
[wInWarehouseRid] [bigint] NOT NULL,
[wInUsrRid] [bigint] NOT NULL,
[wInDt] [datetime2] NULL,
[wRemarks] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wMovementStatus] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eStockMovement_wStatus] DEFAULT ('A'),
[wCrtDt] [datetime2] NOT NULL,
[wCrtBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL
) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[eStockMovement] ADD CONSTRAINT [PK_eStockMovement] PRIMARY KEY CLUSTERED  ([RowID]) ON [CRM_DATA]
GO

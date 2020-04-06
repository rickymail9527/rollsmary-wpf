CREATE TABLE [dbo].[eStockMovementDtl]
(
[RowID] [bigint] NOT NULL,
[wStockMovementRid] [bigint] NOT NULL,
[wSalesType] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wTotalCostHKD] [numeric] (18, 4) NOT NULL,
[wItemRid] [bigint] NOT NULL,
[wItemQty] [int] NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eStockMovementDtl_wStatus] DEFAULT ('A'),
[wCrtDt] [datetime2] NOT NULL,
[wCrtBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wPurchaseRid] [bigint] NOT NULL CONSTRAINT [DF__eStockMov__wPurc__6E6DCD86] DEFAULT ((0))
) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[eStockMovementDtl] ADD CONSTRAINT [PK_eStockMovementDtl] PRIMARY KEY CLUSTERED  ([RowID]) ON [CRM_DATA]
GO

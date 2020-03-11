CREATE TABLE [dbo].[eStockAdjustmentDtl]
(
[RowID] [bigint] NOT NULL,
[wStockAdjustmentRid] [bigint] NOT NULL,
[wTotalCostHKD] [numeric] (18, 4) NOT NULL,
[wItemRid] [bigint] NOT NULL,
[wItemQty] [int] NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eStockAjustmentDtl_wStatus] DEFAULT ('A'),
[wCrtDt] [datetime2] NOT NULL,
[wCrtBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wAdjustGroup] [int] NOT NULL CONSTRAINT [DF__eStockAdj__wAdju__73DC8E19] DEFAULT ((1))
) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[eStockAdjustmentDtl] ADD CONSTRAINT [PK_eStockAjustmentDtl] PRIMARY KEY CLUSTERED  ([RowID]) ON [CRM_DATA]
GO

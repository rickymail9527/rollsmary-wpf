CREATE TABLE [dbo].[eStockSalesItem]
(
[RowID] [bigint] NOT NULL,
[wStockSalesDtlRid] [bigint] NOT NULL,
[wPurchaseRid] [bigint] NOT NULL,
[wQty] [int] NOT NULL,
[wUnitCostHKD] [numeric] (18, 4) NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eStockSalesItem_wStatus] DEFAULT ('A'),
[wCrtDt] [datetime2] NOT NULL,
[wCrtBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL
) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[eStockSalesItem] ADD CONSTRAINT [PK_eStockSalesItem] PRIMARY KEY CLUSTERED  ([RowID]) ON [CRM_DATA]
GO

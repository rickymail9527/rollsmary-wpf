CREATE TABLE [dbo].[eStockInventory]
(
[RowID] [bigint] NOT NULL,
[wWarehouseRid] [bigint] NOT NULL,
[wPurchaseRid] [bigint] NOT NULL,
[wItemRid] [bigint] NOT NULL,
[wQty] [int] NOT NULL,
[wOnHoldQty] [int] NOT NULL,
[wOriQty] [int] NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eStockInventory_wStatus] DEFAULT ('A'),
[wCrtDt] [datetime2] NOT NULL,
[wUpdDt] [datetime2] NOT NULL
) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[eStockInventory] ADD CONSTRAINT [PK_eStockInventory] PRIMARY KEY CLUSTERED  ([RowID]) ON [CRM_DATA]
GO

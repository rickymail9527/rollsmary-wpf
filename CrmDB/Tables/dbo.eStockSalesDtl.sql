CREATE TABLE [dbo].[eStockSalesDtl]
(
[RowID] [bigint] NOT NULL,
[wStockSalesRid] [bigint] NOT NULL,
[wItemRid] [bigint] NOT NULL,
[wTotalCostHKD] [numeric] (18, 4) NOT NULL,
[wTotalPriceHKD] [numeric] (18, 4) NOT NULL,
[wQty] [int] NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eStockSalesDtl_wStatus] DEFAULT ('A'),
[wCrtDt] [datetime2] NOT NULL,
[wCrtBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wUnitPriceHKD] [numeric] (18, 4) NOT NULL,
[wLotNo] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eStockSal__wLotN__65D88785] DEFAULT ('')
) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[eStockSalesDtl] ADD CONSTRAINT [PK_eStockSalesDtl] PRIMARY KEY CLUSTERED  ([RowID]) ON [CRM_DATA]
GO
EXEC sp_addextendedproperty N'MS_Description', N'批次號碼', 'SCHEMA', N'dbo', 'TABLE', N'eStockSalesDtl', 'COLUMN', N'RowID'
GO

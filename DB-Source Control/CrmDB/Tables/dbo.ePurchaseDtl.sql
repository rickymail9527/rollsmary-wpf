CREATE TABLE [dbo].[ePurchaseDtl]
(
[RowID] [bigint] NOT NULL,
[wPurchaseRid] [bigint] NOT NULL,
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCurrRate] [numeric] (12, 6) NOT NULL,
[wUnitCost] [numeric] (18, 4) NOT NULL,
[wQty] [int] NOT NULL,
[wItemRid] [bigint] NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_ePurchaseDtl_wStatus] DEFAULT ('A'),
[wCrtDt] [datetime2] NOT NULL,
[wCrtBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wStockInQty] [int] NOT NULL CONSTRAINT [DF_ePurchaseDtl_wStockInQty] DEFAULT ((0)),
[wValidDate] [datetime2] NULL,
[wHandleStatus] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__ePurchase__wHand__13B460CE] DEFAULT (''),
[wHandleRemark] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__ePurchase__wHand__14A88507] DEFAULT ('')
) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[ePurchaseDtl] ADD CONSTRAINT [PK_ePurchaseDtl] PRIMARY KEY CLUSTERED  ([RowID]) ON [CRM_DATA]
GO
EXEC sp_addextendedproperty N'MS_Description', N'處理備註 ', 'SCHEMA', N'dbo', 'TABLE', N'ePurchaseDtl', 'COLUMN', N'wHandleRemark'
GO
EXEC sp_addextendedproperty N'MS_Description', N'處理狀況', 'SCHEMA', N'dbo', 'TABLE', N'ePurchaseDtl', 'COLUMN', N'wHandleStatus'
GO

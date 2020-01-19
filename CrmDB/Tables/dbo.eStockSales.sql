CREATE TABLE [dbo].[eStockSales]
(
[RowID] [bigint] NOT NULL,
[wDebitCompNo] [int] NOT NULL CONSTRAINT [DF_eStockSales_wSettleCounterRid] DEFAULT ((0)),
[wOutWarehouseRid] [bigint] NOT NULL,
[wRefNo] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wSalesType] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wPaymentMethod] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wSalesDt] [datetime2] NOT NULL,
[wSalesDeptCd] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wDebitDt] [datetime2] NOT NULL,
[wSalesmanRid] [bigint] NOT NULL,
[wDebitAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRecipientAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCurrCode] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wSalesTotalPrice] [numeric] (18, 4) NOT NULL,
[wExpenseAmount] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eStockSales_wExpenseAmount] DEFAULT ((0)),
[wGiftReasonCd] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eStockSales_wGiftReasonCd] DEFAULT (''),
[wSalesStatus] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eStockSales_wStatus] DEFAULT ('A'),
[wCrtDt] [datetime2] NOT NULL,
[wCrtBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wCancelDebitBy] [bigint] NULL,
[wCancelDebitDt] [datetime2] NULL,
[wCancelBy] [bigint] NULL,
[wCancelDt] [datetime2] NULL,
[wCancelReasonCd] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eStockSales_wCancelReasonCd] DEFAULT (''),
[wCancelOtherReason] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wDebitCounterRid] [bigint] NOT NULL CONSTRAINT [DF_eStockSales_wDebitCounterRid] DEFAULT ((0)),
[wTotalCost] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eStockSal__wTota__79006A92] DEFAULT ((0.0000)),
[wIsBorrowGoods] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eStockSal__wIsBo__2C15FA44] DEFAULT ('N'),
[wRemark] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wPickupDt] [datetime2] NULL
) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[eStockSales] ADD CONSTRAINT [PK_eStockSales] PRIMARY KEY CLUSTERED  ([RowID]) ON [CRM_DATA]
GO
EXEC sp_addextendedproperty N'MS_Description', N'', 'SCHEMA', N'dbo', 'TABLE', N'eStockSales', 'COLUMN', N'RowID'
GO
EXEC sp_addextendedproperty N'MS_Description', N'借貨', 'SCHEMA', N'dbo', 'TABLE', N'eStockSales', 'COLUMN', N'wIsBorrowGoods'
GO
EXEC sp_addextendedproperty N'MS_Description', N'總成本', 'SCHEMA', N'dbo', 'TABLE', N'eStockSales', 'COLUMN', N'wTotalCost'
GO

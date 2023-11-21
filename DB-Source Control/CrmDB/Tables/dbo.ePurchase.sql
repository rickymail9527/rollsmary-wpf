CREATE TABLE [dbo].[ePurchase]
(
[RowID] [bigint] NOT NULL,
[wLotNo] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wBatchNo] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wVendorRid] [bigint] NOT NULL,
[wInWarehouseRid] [bigint] NOT NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCurrCode] [char] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCurrRate] [numeric] (12, 6) NOT NULL,
[wCost] [numeric] (18, 4) NOT NULL,
[wType] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRemarks] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wPurchaseStatus] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wPayExpiryDt] [datetime2] NOT NULL CONSTRAINT [DF_ePurchase_wPayExpiryDt] DEFAULT ('2099-12-31'),
[wSettleBy] [bigint] NOT NULL CONSTRAINT [DF_ePurchase_wSettleBy] DEFAULT ((0)),
[wSettleDt] [datetime2] NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_ePurchase_wStatus] DEFAULT ('A'),
[wCrtDt] [datetime2] NOT NULL,
[wCrtBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wNoticeRecord] [nvarchar] (300) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wStoreLocation] [nvarchar] (300) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wMaturityDate] [datetime2] NULL,
[wGuestCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wReceiptDate] [datetime2] NULL,
[wNotifier] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__ePurchase__wNoti__5B5AF912] DEFAULT (''),
[wTelephone] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS MASKED WITH (FUNCTION = 'partial(1, "X", 0)') NULL CONSTRAINT [DF__ePurchase__wTele__5C4F1D4B] DEFAULT (''),
[wServiceCounterRid] [bigint] NOT NULL CONSTRAINT [DF__ePurchase__wServ__6113D268] DEFAULT ((0)),
[wPurchaseCounterRid] [bigint] NULL
)
GO
ALTER TABLE [dbo].[ePurchase] ADD CONSTRAINT [PK_ePurchase] PRIMARY KEY CLUSTERED ([RowID])
GO

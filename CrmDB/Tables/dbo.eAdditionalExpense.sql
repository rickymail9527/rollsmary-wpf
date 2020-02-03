CREATE TABLE [dbo].[eAdditionalExpense]
(
[RowID] [bigint] NOT NULL,
[wOrderNo] [nvarchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wBookingRid] [bigint] NOT NULL,
[wRoomBookingRid] [bigint] NOT NULL CONSTRAINT [DF_eAdditionalExpenses_wRoomBookingRid] DEFAULT ((-1)),
[wExpenseType] [bigint] NOT NULL,
[wExpenseSubtype] [bigint] NOT NULL,
[wPaymentMethod] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wReceiptNo] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAdditionalExpenses_wReceiptNo] DEFAULT (''),
[wExpAmt] [numeric] (18, 4) NOT NULL,
[wTotalAmt] [numeric] (18, 4) NOT NULL,
[wCost] [numeric] (18, 4) NOT NULL,
[wCurrcode] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wIsUseBlackCard] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRemark] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wSeqNo] [int] NOT NULL,
[wCrtDt] [datetime2] NOT NULL,
[wCrtBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wBookingStatus] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAdditionalExpense_wBookingStatus] DEFAULT ('P'),
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAdditionalExpense_wStatus] DEFAULT ('A'),
[wBookingRefRid] [bigint] NOT NULL,
[wSpaRid] [bigint] NOT NULL CONSTRAINT [DF_eAdditionalExpenses_wSpaRid] DEFAULT ((-1)),
[wRestaurantRid] [bigint] NOT NULL CONSTRAINT [DF_eAdditionalExpenses_wRestaurantRid] DEFAULT ((-1)),
[wTravelAgencyRid] [bigint] NOT NULL CONSTRAINT [DF_eAdditionalExpense_wTravelAgencyRid] DEFAULT ('0'),
[wUnqualifiedRid] [bigint] NOT NULL CONSTRAINT [DF_eAdditionalExpense_wUnqualifiedRid] DEFAULT ((0)),
[wPersonRid] [varchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL
) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[eAdditionalExpense] ADD CONSTRAINT [PK_eAdditionalExpenses] PRIMARY KEY CLUSTERED  ([RowID]) ON [CRM_DATA]
GO
CREATE NONCLUSTERED INDEX [PI_eAdditionalExpense_01] ON [dbo].[eAdditionalExpense] ([wBookingRefRid]) INCLUDE ([RowID]) ON [CRM_DATA]
GO
CREATE NONCLUSTERED INDEX [PI_eAdditionalExpense_02] ON [dbo].[eAdditionalExpense] ([wBookingRid], [wExpenseType], [wBookingStatus]) ON [CRM_DATA]
GO
CREATE NONCLUSTERED INDEX [PI_eAdditionalExpense_04] ON [dbo].[eAdditionalExpense] ([wRoomBookingRid], [wStatus]) INCLUDE ([RowID], [wBookingRefRid], [wBookingRid], [wBookingStatus], [wCost], [wCrtBy], [wCrtDt], [wCurrcode], [wExpAmt], [wExpenseSubtype], [wExpenseType], [wIsUseBlackCard], [wOrderNo], [wPaymentMethod], [wReceiptNo], [wRemark], [wRestaurantRid], [wSeqNo], [wSpaRid], [wTotalAmt], [wTravelAgencyRid], [wUpdBy], [wUpdDt]) ON [CRM_DATA]
GO
CREATE NONCLUSTERED INDEX [PI_eAdditionalExpense_03] ON [dbo].[eAdditionalExpense] ([wRoomBookingRid], [wStatus]) INCLUDE ([wBookingStatus], [wExpenseType], [wPaymentMethod]) ON [CRM_DATA]
GO

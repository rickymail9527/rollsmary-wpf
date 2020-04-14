CREATE TABLE [dbo].[eBookingVisa]
(
[RowId] [bigint] NOT NULL,
[wBookingRid] [bigint] NOT NULL,
[wOrderNo] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eBookingVisa_wOrderNo] DEFAULT ((0)),
[wApplyDt] [datetime2] NOT NULL CONSTRAINT [DF_eBookingVisa_wApplyDt] DEFAULT (getdate()),
[wPlaceOfIssue] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eBookingVisa_wPlaceOfIssue] DEFAULT (''),
[wCurrCode] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eBookingVisa_wCurrency] DEFAULT ('HKD'),
[wPaymentMethod] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eBookingVisa_wPaymentMethod] DEFAULT (''),
[wExpAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eBookingVisa_wExpenseAmt] DEFAULT ((0)),
[wTotalAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eBookingVisa_wTotalAmt] DEFAULT ((0)),
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eBookingVisa_wStatus_1] DEFAULT ('A'),
[wCrtBy] [bigint] NOT NULL CONSTRAINT [DF_eBookingVisa_wCrtBy] DEFAULT ((0)),
[wCrtDt] [datetime2] NOT NULL CONSTRAINT [DF_eBookingVisa_wCrtDt] DEFAULT (getdate()),
[wUpdBy] [bigint] NOT NULL CONSTRAINT [DF_eBookingVisa_wUpdBy] DEFAULT ((0)),
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF_eBookingVisa_wUpdDt] DEFAULT (getdate()),
[wReceiptNo] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eBookingVisa_wReceiptNo] DEFAULT (''),
[wTravelAgencyRid] [bigint] NOT NULL CONSTRAINT [DF_eBookingVisa_wTravelAgencyRid] DEFAULT ((-1)),
[wQuantity] [int] NOT NULL CONSTRAINT [DF_eBookingVisa_wQuantity] DEFAULT ((0)),
[wUnitPrice] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eBookingVisa_wUnitPrice] DEFAULT ((0)),
[wCost] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eBookingVisa_wCost] DEFAULT ((0)),
[wAdditionalExp] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eBookingVisa_wAdditionalExp] DEFAULT ((0)),
[wRemark] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eBookingVisa_wRemark] DEFAULT (''),
[wBookingStatus] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eBookingVisa_wStatus] DEFAULT ('P'),
[wUseBlackCard] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eBookingVisa_wUseBlackCard] DEFAULT ('N'),
[wUnqualifiedRid] [bigint] NOT NULL CONSTRAINT [DF_eBookingVisa_wUnqualifiedRid] DEFAULT ((0))
) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[eBookingVisa] ADD CONSTRAINT [PK_eBookingVisa] PRIMARY KEY CLUSTERED  ([RowId]) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[eBookingVisa] ADD CONSTRAINT [FK_eBookingVisa_eBooking] FOREIGN KEY ([wBookingRid]) REFERENCES [dbo].[eBooking] ([RowID])
GO

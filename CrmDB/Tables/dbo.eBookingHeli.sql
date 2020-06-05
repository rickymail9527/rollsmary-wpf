CREATE TABLE [dbo].[eBookingHeli]
(
[RowID] [bigint] NOT NULL,
[wBookingRid] [bigint] NOT NULL,
[wTicketId] [bigint] NOT NULL,
[wOrderNo] [nvarchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wBookingLocation] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wUseBlackCardFlag] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wPaymentMethod] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wReceiptNo] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eBookingHeli_wReceiptNo] DEFAULT (''),
[wRouteRid] [bigint] NOT NULL,
[wDepartDt] [datetime2] NOT NULL,
[wUnitAmt] [numeric] (18, 4) NOT NULL,
[wQuantity] [int] NOT NULL,
[wExpAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eBookingHeli_wExpAmt] DEFAULT ((0)),
[wTotalAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eBookingHeli_wTotalAmt] DEFAULT ((0)),
[wCost] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eBookingHeli_wCost] DEFAULT ((0)),
[wCurrCode] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAdditionalExp] [numeric] (18, 4) NOT NULL,
[wRemark] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wSeqNo] [int] NOT NULL,
[wCrtDt] [datetime2] NOT NULL,
[wCrtBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wBookingStatus] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eBookingHeli_wBookingStatus] DEFAULT ('P'),
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eBookingHeli_wStatus] DEFAULT ('A'),
[wHandlingFee] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eBookingHeli_wHandlingFee] DEFAULT ((0)),
[wIsCharteredFlight] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eBookingHeli_wIsCharteredFlight_1] DEFAULT (''),
[wChangeOrderCount] [int] NOT NULL CONSTRAINT [DF_eBookingHeli_wChangeOrderCount_1] DEFAULT ((0)),
[wUnqualifiedRid] [bigint] NOT NULL CONSTRAINT [DF_eBookingHeli_wUnqualifiedRid] DEFAULT ((0))
) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[eBookingHeli] ADD CONSTRAINT [PK_eBookingHeli] PRIMARY KEY CLUSTERED  ([RowID]) ON [CRM_DATA]
GO
CREATE NONCLUSTERED INDEX [PI_eBookingHeli_01] ON [dbo].[eBookingHeli] ([wBookingRid]) ON [CRM_DATA]
GO
EXEC sp_addextendedproperty N'MS_Description', N'Additional expenses for services: e.g. Handling fee for correction of tickets ', 'SCHEMA', N'dbo', 'TABLE', N'eBookingHeli', 'COLUMN', N'wAdditionalExp'
GO
EXEC sp_addextendedproperty N'MS_Description', N'Refer to LookUp.HELICOPTER_BOOKING_LOCATION', 'SCHEMA', N'dbo', 'TABLE', N'eBookingHeli', 'COLUMN', N'wBookingLocation'
GO
EXEC sp_addextendedproperty N'MS_Description', N'LookUp Table, (refer to CURRENCY)', 'SCHEMA', N'dbo', 'TABLE', N'eBookingHeli', 'COLUMN', N'wCurrCode'
GO
EXEC sp_addextendedproperty N'MS_Description', N'Departure datetime', 'SCHEMA', N'dbo', 'TABLE', N'eBookingHeli', 'COLUMN', N'wDepartDt'
GO
EXEC sp_addextendedproperty N'MS_Description', N'Expenses Amount', 'SCHEMA', N'dbo', 'TABLE', N'eBookingHeli', 'COLUMN', N'wExpAmt'
GO
EXEC sp_addextendedproperty N'MS_Description', N'Refer to LookUp.PAYMENT_TYPE', 'SCHEMA', N'dbo', 'TABLE', N'eBookingHeli', 'COLUMN', N'wPaymentMethod'
GO
EXEC sp_addextendedproperty N'MS_Description', N'If choose debit card or bank transfer, then the receipt no. field will appear and should be filled in ', 'SCHEMA', N'dbo', 'TABLE', N'eBookingHeli', 'COLUMN', N'wReceiptNo'
GO
EXEC sp_addextendedproperty N'MS_Description', N'refer to mRoute.ID', 'SCHEMA', N'dbo', 'TABLE', N'eBookingHeli', 'COLUMN', N'wRouteRid'
GO
EXEC sp_addextendedproperty N'MS_Description', N'Total price of the tickets ', 'SCHEMA', N'dbo', 'TABLE', N'eBookingHeli', 'COLUMN', N'wTotalAmt'
GO
EXEC sp_addextendedproperty N'MS_Description', N'The price of every single ticket', 'SCHEMA', N'dbo', 'TABLE', N'eBookingHeli', 'COLUMN', N'wUnitAmt'
GO
EXEC sp_addextendedproperty N'MS_Description', N'Use Black Card? (Checkbox)', 'SCHEMA', N'dbo', 'TABLE', N'eBookingHeli', 'COLUMN', N'wUseBlackCardFlag'
GO

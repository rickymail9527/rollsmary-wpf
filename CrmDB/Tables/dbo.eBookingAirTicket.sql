CREATE TABLE [dbo].[eBookingAirTicket]
(
[RowID] [bigint] NOT NULL,
[wBookingRid] [bigint] NOT NULL,
[wOrderNo] [nvarchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wTravelAgencyRid] [bigint] NOT NULL CONSTRAINT [DF_eBookingAirTicket_wTravelAgency] DEFAULT ((-1)),
[wExpiryDt] [datetime2] NOT NULL,
[wQuantity] [int] NOT NULL,
[wExpAmt] [numeric] (18, 4) NOT NULL,
[wTotalAmt] [numeric] (18, 4) NOT NULL,
[wTotalCost] [numeric] (18, 4) NOT NULL,
[wIsRefund] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wChangeTicket] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wPaymentMethod] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wReceiptNo] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eBookingAirTicket_wReceiptNo] DEFAULT (''),
[wCurrCode] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAdditionalExp] [numeric] (18, 4) NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eBookingAirTicket_wStatus_1] DEFAULT ('A'),
[wSeqNo] [int] NOT NULL,
[wCrtDt] [datetime2] NOT NULL,
[wCrtBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wRemark] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wFlightType] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eBookingAirTicket_wFlightType] DEFAULT ((-1)),
[wBookingStatus] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eBookingAirTicket_wStatus] DEFAULT ('P'),
[wUnqualifiedRid] [bigint] NOT NULL CONSTRAINT [DF_eBookingAirTicket_wUnqualifiedRid] DEFAULT ((0))
) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[eBookingAirTicket] ADD CONSTRAINT [PK_eBookingAirTicket] PRIMARY KEY CLUSTERED  ([RowID]) ON [CRM_DATA]
GO
CREATE NONCLUSTERED INDEX [PI_eBookingAirTicket_01] ON [dbo].[eBookingAirTicket] ([wBookingRid]) ON [CRM_DATA]
GO
EXEC sp_addextendedproperty N'MS_Description', N'Additional expenses for services: e.g. Handling fee for correction of tickets ', 'SCHEMA', N'dbo', 'TABLE', N'eBookingAirTicket', 'COLUMN', N'wAdditionalExp'
GO
EXEC sp_addextendedproperty N'MS_Description', N'LookUp Table, (refer to AIR_TICKET_CHANGE_OPTION)', 'SCHEMA', N'dbo', 'TABLE', N'eBookingAirTicket', 'COLUMN', N'wChangeTicket'
GO
EXEC sp_addextendedproperty N'MS_Description', N'(refer to CURRENCY)', 'SCHEMA', N'dbo', 'TABLE', N'eBookingAirTicket', 'COLUMN', N'wCurrCode'
GO
EXEC sp_addextendedproperty N'MS_Description', N'LookUp Table, (refer to PAYMENT_TYPE)', 'SCHEMA', N'dbo', 'TABLE', N'eBookingAirTicket', 'COLUMN', N'wPaymentMethod'
GO
EXEC sp_addextendedproperty N'MS_Description', N'If choose debit card or bank transfer, then the receipt no. field will appear and should be filled in ', 'SCHEMA', N'dbo', 'TABLE', N'eBookingAirTicket', 'COLUMN', N'wReceiptNo'
GO
EXEC sp_addextendedproperty N'MS_Description', N'refer to mPerson ', 'SCHEMA', N'dbo', 'TABLE', N'eBookingAirTicket', 'COLUMN', N'wTravelAgencyRid'
GO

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
)
GO
ALTER TABLE [dbo].[eBookingAirTicket] ADD CONSTRAINT [PK_eBookingAirTicket] PRIMARY KEY CLUSTERED  ([RowID])
GO
CREATE NONCLUSTERED INDEX [PI_eBookingAirTicket_01] ON [dbo].[eBookingAirTicket] ([wBookingRid])
GO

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
)
GO
ALTER TABLE [dbo].[eBookingHeli] ADD CONSTRAINT [PK_eBookingHeli] PRIMARY KEY CLUSTERED  ([RowID])
GO
CREATE NONCLUSTERED INDEX [PI_eBookingHeli_01] ON [dbo].[eBookingHeli] ([wBookingRid])
GO

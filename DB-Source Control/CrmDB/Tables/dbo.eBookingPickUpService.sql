CREATE TABLE [dbo].[eBookingPickUpService]
(
[RowID] [bigint] NOT NULL,
[wBookingRid] [bigint] NOT NULL,
[wOrderNo] [nvarchar] (60) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wServiceType] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wApplyDt] [datetime2] NOT NULL,
[wDriverName] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wDriverPhone] [nvarchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCarNo] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wQuantity] [int] NOT NULL CONSTRAINT [DF_eBookingPickUpService_wQuantity] DEFAULT ((0)),
[wCurrCode] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wPaymentMethod] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wExpenseAmt] [numeric] (18, 4) NOT NULL,
[wTotalAmt] [numeric] (18, 4) NOT NULL,
[wTotalCost] [numeric] (18, 4) NOT NULL,
[wRemark] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eBookingPickUpService_wStatus] DEFAULT ('A'),
[wReceiptNo] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eBookingPickUpService_wReceiptNo] DEFAULT (''),
[wSeqNo] [int] NOT NULL,
[wCrtDt] [datetime2] NOT NULL,
[wCrtBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wTravelAgencyRid] [bigint] NOT NULL CONSTRAINT [DF_eBookingPickUpService_wTravelAgencyRid] DEFAULT ((-1)),
[wRelatedOrderNo] [nvarchar] (60) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eBookingPickUpService_wRelatedOrderNo] DEFAULT (''),
[wDisplayName] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS MASKED WITH (FUNCTION = 'partial(1, "X", 0)') NOT NULL CONSTRAINT [DF_eBookingPickUpService_wDisplayName] DEFAULT (''),
[wUnitPrice] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eBookingPickUpService_wUnitPrice] DEFAULT ((0)),
[wAdditionalExp] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eBookingPickUpService_wAdditionalExp] DEFAULT ((0)),
[wUseBlackCard] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eBookingPickUpService_wUseBlackCard] DEFAULT ('N'),
[wBookingStatus] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eBookingPickUpService_wBookingStatus] DEFAULT ('P'),
[wFlightNo] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eBookingPickUpService_wFlightNo] DEFAULT (''),
[wDepartAirport] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eBookingPickUpService_wDepartAirport] DEFAULT (''),
[wDestination] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eBookingPickUpService_wDestination] DEFAULT (''),
[wDepartDt] [datetime2] NOT NULL CONSTRAINT [DF_eBookingPickUpService_wDepartDt] DEFAULT ('0001-01-01 00:00:00.0000000'),
[wArrivalDt] [datetime2] NOT NULL CONSTRAINT [DF_eBookingPickUpService_wArrivalDt] DEFAULT ('0001-01-01 00:00:00.0000000'),
[wUnqualifiedRid] [bigint] NOT NULL CONSTRAINT [DF_eBookingPickUpService_wUnqualifiedRid] DEFAULT ((0))
)
GO
ALTER TABLE [dbo].[eBookingPickUpService] ADD CONSTRAINT [PK_eBookingPickUpService] PRIMARY KEY CLUSTERED ([RowID])
GO
CREATE NONCLUSTERED INDEX [PI_eBookingPickUpService_01] ON [dbo].[eBookingPickUpService] ([wBookingRid])
GO

CREATE TABLE [dbo].[eBookingCheckInService]
(
[RowId] [bigint] NOT NULL,
[wBookingRid] [bigint] NOT NULL,
[wBookDt] [datetime2] NOT NULL CONSTRAINT [DF_eCheckInService_wBookDt] DEFAULT (getdate()),
[wExpAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eCheckInService_wExpenseAmt] DEFAULT ((0)),
[wTotalAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eCheckInService_wTotalAmt] DEFAULT ((0)),
[wPaymentMethod] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eCheckInService_wPaymentMethod] DEFAULT (''),
[wReceiptNo] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eCheckInService_wRecieptNo] DEFAULT ((0)),
[wCurrCode] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eCheckInService_wCurrency] DEFAULT ('HKD'),
[wExtraFee] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eCheckInService_wExtraFee] DEFAULT ((0)),
[wRemark] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eCheckInService_wRemark] DEFAULT (''),
[wCrtBy] [bigint] NOT NULL CONSTRAINT [DF_eCheckInService_wCrtBy] DEFAULT ((0)),
[wCrtDt] [datetime] NOT NULL CONSTRAINT [DF_eCheckInService_wCrtDt] DEFAULT (getdate()),
[wTicketCollectionRid] [bigint] NOT NULL CONSTRAINT [DF_eCheckInService_wTicketCollectionRid] DEFAULT ((0)),
[wBookingDateRid] [bigint] NOT NULL CONSTRAINT [DF_eCheckInService_wBookingDateRid] DEFAULT ((0)),
[wServiceCounterRid] [bigint] NOT NULL CONSTRAINT [DF_eCheckInService_wServiceCounterRid] DEFAULT ((0)),
[wOrderNo] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eCheckInService_wOrderNo] DEFAULT ((0)),
[wUpdBy] [bigint] NOT NULL CONSTRAINT [DF_eCheckInService_wUpdBy] DEFAULT ((0)),
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF_eCheckInService_wUpdDt] DEFAULT (getdate()),
[wSupplier] [bigint] NOT NULL CONSTRAINT [DF_eCheckInService_wSupplier_1] DEFAULT ((-1)),
[wRelatedOrderNo] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eCheckInService_wRelatedOrderNo_1] DEFAULT (''),
[wArrivalTimeToG15nG16] [datetime2] NOT NULL CONSTRAINT [DF_eCheckInService_wArrivalTimeToG15nG16_1] DEFAULT (getdate()),
[wNoOfBaggage] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eCheckInService_wNoOfBaggage_1] DEFAULT ((-1)),
[wPassengerName] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS MASKED WITH (FUNCTION = 'partial(1, "X", 0)') NOT NULL CONSTRAINT [DF_eCheckInService_wPassengerName_1] DEFAULT (''),
[wPassengerPhoneTel] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS MASKED WITH (FUNCTION = 'partial(1, "X", 0)') NULL CONSTRAINT [DF_eCheckInService_wPassengerPhoneTel_1] DEFAULT (''),
[wVIPRoom] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eCheckInService_wVIPRoom_1] DEFAULT (''),
[wVIPRoomPrice] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eCheckInService_wVIPRoomPrice_1] DEFAULT ((-1)),
[wUnitPrice] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eCheckInService_wUnitPrice_1] DEFAULT ((-1)),
[wQuantity] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eCheckInService_wQuantity_1] DEFAULT ((-1)),
[wCost] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eCheckInService_wCost_1] DEFAULT ((-1)),
[wSeatRequest] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eCheckInService_wSeatRequest_1] DEFAULT (''),
[wAdditionalFee] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eCheckInService_wAdditionalFee_1] DEFAULT ((0)),
[wCheckInRemarks] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eCheckInService_wCheckInRemarks_1] DEFAULT (''),
[wFlightNo] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eBookingCheckInService_wFlightNo_1] DEFAULT (''),
[wDepartAirport] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eBookingCheckInService_wDepartAirport_1] DEFAULT (''),
[wDestination] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eBookingCheckInService_wDestination_1] DEFAULT (''),
[wDepartDt] [datetime2] NOT NULL CONSTRAINT [DF_eBookingCheckInService_wDepartDt_1] DEFAULT ('0001-01-01 00:00:00.0000000'),
[wArrivalDt] [datetime2] NOT NULL CONSTRAINT [DF_eBookingCheckInService_wArrivalDt_1] DEFAULT ('0001-01-01 00:00:00.0000000'),
[wBookingStatus] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eCheckInService_wStatus] DEFAULT ('P'),
[wUnqualifiedRid] [bigint] NOT NULL CONSTRAINT [DF_eBookingCheckInService_wUnqualifiedRid] DEFAULT ((0)),
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eBookingCheckInService_wStatus] DEFAULT ('A')
)
GO
ALTER TABLE [dbo].[eBookingCheckInService] ADD CONSTRAINT [PK_eCheckInService] PRIMARY KEY CLUSTERED ([RowId])
GO
CREATE NONCLUSTERED INDEX [PI_eBookingCheckInService_01] ON [dbo].[eBookingCheckInService] ([wBookingRid])
GO

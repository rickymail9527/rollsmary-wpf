CREATE TABLE [dbo].[eBookingShow]
(
[RowID] [bigint] NOT NULL,
[wBookingRid] [bigint] NOT NULL,
[wShowRid] [bigint] NOT NULL,
[wOrderNo] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wTravelAgencyRid] [bigint] NOT NULL,
[wSupplier] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wShowDt] [datetime2] NOT NULL,
[wCurrCode] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wTotalAmt] [numeric] (18, 4) NOT NULL,
[wExpenseAmt] [numeric] (18, 4) NOT NULL,
[wTotalCost] [numeric] (18, 4) NOT NULL,
[wPaymentMethod] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wUseBlackCard] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRemark] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eBookingShow_wStatus] DEFAULT ('A'),
[wCrtBy] [bigint] NOT NULL,
[wCrtDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wTotalQuantity] [int] NOT NULL,
[wReceiptNo] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eBookingShow_wReceiptNo] DEFAULT (''),
[wHaveTicket] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eBookingShow_wHaveTicket_1] DEFAULT ('N'),
[wScalpedTicket] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eBookingShow_wScalpedTicket_1] DEFAULT ('N'),
[wGetTicketTime] [datetime2] NOT NULL CONSTRAINT [DF_eBookingShow_wGetTicketTime_1] DEFAULT (getdate()),
[wBookingStatus] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eBookingShow_wBookingStatus] DEFAULT ('P'),
[wOtherName] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eBookingShow_wOtherName] DEFAULT (''),
[wUnqualifiedRid] [bigint] NOT NULL CONSTRAINT [DF_eBookingShow_wUnqualifiedRid] DEFAULT ((0))
) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[eBookingShow] ADD CONSTRAINT [PK_eBookingShow] PRIMARY KEY CLUSTERED  ([RowID]) ON [CRM_DATA]
GO

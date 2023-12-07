CREATE TABLE [dbo].[eBookingRestaurant]
(
[RowID] [bigint] NOT NULL,
[wBookingRid] [bigint] NOT NULL,
[wRestaurantRid] [bigint] NOT NULL,
[wNoOfPpl] [int] NOT NULL,
[wBookingDt] [datetime2] NOT NULL,
[wDiningArea] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eBookingRestaurant_wDiningArea] DEFAULT (''),
[wRemark] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eBookingRestaurant_wStatus] DEFAULT ('A'),
[wCrtBy] [bigint] NOT NULL,
[wCrtDt] [datetime2] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wReserveName] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS MASKED WITH (FUNCTION = 'partial(1, "X", 0)') NOT NULL CONSTRAINT [DF_eBookingRestaurant_wReserveName_1] DEFAULT (''),
[wReservePhoneNo] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS MASKED WITH (FUNCTION = 'partial(1, "X", 0)') NOT NULL CONSTRAINT [DF_eBookingRestaurant_wReservePhoneNo_1] DEFAULT (''),
[wIsMinCharge] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eBookingRestaurant_wIsMinCharge_1] DEFAULT ('N'),
[wMinCharge] [decimal] (18, 2) NOT NULL CONSTRAINT [DF_eBookingRestaurant_wMinCharge_1] DEFAULT ((0)),
[wBookingStatus] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eBookingRestaurant_wBookingStatus] DEFAULT ('P'),
[wAdditionalExp] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eBookingRestaurant_wAdditionalExp] DEFAULT ('0'),
[wAcceptBTM] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eBookingRestaurant_wAcceptBTM] DEFAULT ('N'),
[wUnqualifiedRid] [bigint] NOT NULL CONSTRAINT [DF_eBookingRestaurant_wUnqualifiedRid] DEFAULT ((0)),
[wTravelAgencyRid] [bigint] NOT NULL DEFAULT ((-1)),
[wCurrCode] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eBookingR__wCurr__234BAA19] DEFAULT ('')
)
GO
ALTER TABLE [dbo].[eBookingRestaurant] ADD CONSTRAINT [PK_eRestaurantBooking] PRIMARY KEY CLUSTERED ([RowID])
GO
CREATE NONCLUSTERED INDEX [PI_eBookingRestaurant_01] ON [dbo].[eBookingRestaurant] ([wBookingRid])
GO
ALTER TABLE [dbo].[eBookingRestaurant] ADD CONSTRAINT [FK_eRestaurantBooking_eBooking] FOREIGN KEY ([wBookingRid]) REFERENCES [dbo].[eBooking] ([RowID])
GO

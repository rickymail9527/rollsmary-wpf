CREATE TABLE [dbo].[eBookingHotel]
(
[RowID] [bigint] NOT NULL,
[wBookingRid] [bigint] NOT NULL,
[wRequestRid] [bigint] NOT NULL,
[wUseTravelAgency] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wTravelAgencyRid] [bigint] NOT NULL,
[wRoomInProgress] [int] NOT NULL,
[wRoomCompleted] [int] NOT NULL,
[wRoomNotArrange] [int] NOT NULL,
[wRoomCancelled] [int] NOT NULL,
[wRoomUnQualified] [int] NOT NULL CONSTRAINT [DF_eBookingHotel_wRoomUnQualified] DEFAULT ((0)),
[wQuantity] [int] NOT NULL,
[wRegion] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wIsAgentHotel] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wStartDate] [date] NOT NULL,
[wEndDate] [date] NOT NULL,
[wDayOfStay] [int] NOT NULL,
[wBedType] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wPaymentMethod] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wReceiptNo] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eBookingHotel_wReceiptNo] DEFAULT (''),
[wRemark] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wSeqNo] [int] NOT NULL CONSTRAINT [DF_eBookingHotelRoom_wSeqNo] DEFAULT ((0)),
[wCrtDt] [datetime2] NOT NULL,
[wCrtBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wBookingStatus] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eBookingHotel_wBookingStatus] DEFAULT ('P'),
[wCounterRid] [bigint] NOT NULL CONSTRAINT [DF_eBookingHotel_wCounterRid_1] DEFAULT ((-1)),
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eBookingHotel_wStatus] DEFAULT ('A'),
[wSource] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eBookingH__wSour__211948E4] DEFAULT ('CRM')
) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[eBookingHotel] ADD CONSTRAINT [PK_eBookingHotel] PRIMARY KEY CLUSTERED  ([RowID]) ON [CRM_DATA]
GO

CREATE TABLE [dbo].[eHotelCheckIn]
(
[RowID] [bigint] NOT NULL,
[wRoomBookingRid] [bigint] NOT NULL,
[wHotelRid] [bigint] NOT NULL,
[wRoomRid] [bigint] NOT NULL,
[wAllotmentGroupRid] [bigint] NOT NULL,
[wRoomNo] [nvarchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wBookingDate] [date] NOT NULL,
[wCurrCode] [char] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wPrice] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eHotelCheckIn_wPrice] DEFAULT ((0)),
[wCost] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eHotelCheckIn_wCost] DEFAULT ((0)),
[wIncludeBreakfast] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eHotelCheckIn_wIncludeBreakfast] DEFAULT ('N'),
[wExtraRoom] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eHotelCheckIn_wExtraRoom] DEFAULT ('N'),
[wDismiss] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eHotelCheckIn_wDismiss] DEFAULT ('N'),
[wExtent] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eHotelCheckIn_wExtent] DEFAULT ('N'),
[wAgencyRoom] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eHotelCheckIn_wAgencyRoom] DEFAULT ('N'),
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eHotelCheckIn_wStatus] DEFAULT ('A'),
[wCrtDt] [datetime2] NOT NULL,
[wCrtBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wHotelChangeRid] [bigint] NOT NULL CONSTRAINT [DF__eHotelChe__wHote__18241030] DEFAULT ((-1)),
[wBreakfastPrice] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eHotelChe__wBrea__4BAEA12E] DEFAULT ((0)),
[wExtraBedPrice] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eHotelChe__wExtr__4CA2C567] DEFAULT ((0)),
[wExtraBed] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eHotelChe__wExtr__4D96E9A0] DEFAULT ('N')
) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[eHotelCheckIn] ADD CONSTRAINT [PK_eHotelCheckIn] PRIMARY KEY CLUSTERED  ([RowID]) ON [CRM_DATA]
GO
CREATE NONCLUSTERED INDEX [PI_eHotelCheckIn_01] ON [dbo].[eHotelCheckIn] ([wRoomBookingRid], [wStatus], [wDismiss]) ON [CRM_DATA]
GO
EXEC sp_addextendedproperty N'MS_Description', N'早餐費', 'SCHEMA', N'dbo', 'TABLE', N'eHotelCheckIn', 'COLUMN', N'wBreakfastPrice'
GO
EXEC sp_addextendedproperty N'MS_Description', N'續房', 'SCHEMA', N'dbo', 'TABLE', N'eHotelCheckIn', 'COLUMN', N'wExtent'
GO
EXEC sp_addextendedproperty N'MS_Description', N'是否加床', 'SCHEMA', N'dbo', 'TABLE', N'eHotelCheckIn', 'COLUMN', N'wExtraBed'
GO
EXEC sp_addextendedproperty N'MS_Description', N'加床費', 'SCHEMA', N'dbo', 'TABLE', N'eHotelCheckIn', 'COLUMN', N'wExtraBedPrice'
GO
EXEC sp_addextendedproperty N'MS_Description', N'額外房', 'SCHEMA', N'dbo', 'TABLE', N'eHotelCheckIn', 'COLUMN', N'wExtraRoom'
GO
EXEC sp_addextendedproperty N'MS_Description', N'關聯eHotelChange.RowId，表示與哪個更改入住日期相關', 'SCHEMA', N'dbo', 'TABLE', N'eHotelCheckIn', 'COLUMN', N'wHotelChangeRid'
GO

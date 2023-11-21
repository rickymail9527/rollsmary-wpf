CREATE TABLE [dbo].[eAllotmentHotelDaily]
(
[RowId] [bigint] NOT NULL,
[wRoomRid] [bigint] NOT NULL,
[wAllotmentGroupRid] [bigint] NOT NULL,
[wDate] [date] NOT NULL,
[wAllotmentQty] [int] NOT NULL,
[wExtraQty] [int] NOT NULL,
[wBookedQty] [int] NOT NULL,
[wCurrCode] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRoomPrice] [numeric] (18, 4) NOT NULL,
[wBreakfastPrice] [numeric] (18, 4) NOT NULL,
[wRoomCost] [numeric] (18, 4) NOT NULL,
[wIsCustomized] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eRoomAllotmentDailyRecord_IsCustomized] DEFAULT ('N'),
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eRoomAllotmentDailyRecord_wStatus] DEFAULT ('A'),
[wCrtDt] [datetime2] NOT NULL,
[wCrtBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wExtraBedPrice] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eAllotmen__wExtB__4ABA7CF5] DEFAULT ((0)),
[wOnHoldQty] [int] NOT NULL CONSTRAINT [DF__eAllotmen__wOnHo__58147813] DEFAULT ((0)),
[wPriceAdjRemark] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eAllotmentHotelDaily_wPriceAdjRemark] DEFAULT ((0))
)
GO
ALTER TABLE [dbo].[eAllotmentHotelDaily] ADD CONSTRAINT [PK_eRoomAllotmentDailyRecord] PRIMARY KEY CLUSTERED ([RowId])
GO
CREATE NONCLUSTERED INDEX [PI_eAllotmentHotelDaily_01] ON [dbo].[eAllotmentHotelDaily] ([wRoomRid], [wAllotmentGroupRid], [wDate]) INCLUDE ([RowId], [wBookedQty], [wExtraQty])
GO
CREATE NONCLUSTERED INDEX [IX_eAllotmentHotelDaily_01] ON [dbo].[eAllotmentHotelDaily] ([wStatus]) INCLUDE ([wAllotmentGroupRid], [wDate], [wRoomRid])
GO

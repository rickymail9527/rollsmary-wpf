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
[wOnHoldQty] [int] NOT NULL CONSTRAINT [DF__eAllotmen__wOnHo__58147813] DEFAULT ((0))
) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[eAllotmentHotelDaily] ADD CONSTRAINT [PK_eRoomAllotmentDailyRecord] PRIMARY KEY CLUSTERED  ([RowId]) ON [CRM_DATA]
GO
CREATE NONCLUSTERED INDEX [PI_eAllotmentHotelDaily_01] ON [dbo].[eAllotmentHotelDaily] ([wRoomRid], [wAllotmentGroupRid], [wDate]) INCLUDE ([RowId], [wBookedQty], [wExtraQty]) ON [CRM_IDX]
GO
CREATE NONCLUSTERED INDEX [IX_eAllotmentHotelDaily_01] ON [dbo].[eAllotmentHotelDaily] ([wStatus]) INCLUDE ([wAllotmentGroupRid], [wDate], [wRoomRid]) ON [CRM_IDX]
GO
EXEC sp_addextendedproperty N'MS_Description', N'加床費用', 'SCHEMA', N'dbo', 'TABLE', N'eAllotmentHotelDaily', 'COLUMN', N'wExtraBedPrice'
GO
EXEC sp_addextendedproperty N'MS_Description', N'停用房額數量：SunTrip新加', 'SCHEMA', N'dbo', 'TABLE', N'eAllotmentHotelDaily', 'COLUMN', N'wOnHoldQty'
GO

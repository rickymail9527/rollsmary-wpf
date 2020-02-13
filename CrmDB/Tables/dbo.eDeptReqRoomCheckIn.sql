CREATE TABLE [dbo].[eDeptReqRoomCheckIn]
(
[RowID] [bigint] NOT NULL,
[wDeptRespRoomRID] [bigint] NOT NULL,
[wHotelRID] [bigint] NOT NULL,
[wRoomRID] [bigint] NOT NULL,
[wBookDate] [date] NOT NULL,
[wCurrCode] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCost] [numeric] (18, 4) NOT NULL,
[wPrice] [numeric] (18, 4) NOT NULL,
[wBreakfastPrice] [numeric] (18, 4) NOT NULL,
[wExtraBedPrice] [numeric] (18, 4) NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL
) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[eDeptReqRoomCheckIn] ADD CONSTRAINT [PK__eDeptReq__FFEE7451FEE97093] PRIMARY KEY CLUSTERED  ([RowID]) ON [CRM_DATA]
GO

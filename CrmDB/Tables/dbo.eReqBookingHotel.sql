CREATE TABLE [dbo].[eReqBookingHotel]
(
[RowID] [bigint] NOT NULL,
[wGUID] [uniqueidentifier] NOT NULL,
[wReqBookingRid] [bigint] NOT NULL,
[wHotelRid] [bigint] NOT NULL,
[wHotelRoomRid] [bigint] NOT NULL,
[wCheckInDate] [date] NOT NULL,
[wCheckOutDate] [date] NOT NULL,
[wBigBedRoomQty] [int] NOT NULL,
[wTwinBedRoomQty] [int] NOT NULL,
[wSuiteRoom1Qty] [int] NOT NULL,
[wSuiteRoom2Qty] [int] NOT NULL,
[wSuiteRoom3Qty] [int] NOT NULL,
[wRemark] [nvarchar] (4000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCrtBy] [bigint] NOT NULL,
[wCrtDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL
) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[eReqBookingHotel] ADD CONSTRAINT [PK__eReqBook__FFEE7451AAABD6F6] PRIMARY KEY CLUSTERED  ([RowID]) ON [CRM_DATA]
GO

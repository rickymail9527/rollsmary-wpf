CREATE TABLE [dbo].[eTerminatedAllotment]
(
[wAllotmentGroupRID] [bigint] NULL,
[wAllotmentGroupCode] [varchar] (64) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wAllotmentGroupName] [nvarchar] (128) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wHotelRID] [bigint] NULL,
[wHotelName] [nvarchar] (256) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wHotelRoomRID] [bigint] NULL,
[wHotelRoomName] [nvarchar] (256) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [CRM_DATA]
GO

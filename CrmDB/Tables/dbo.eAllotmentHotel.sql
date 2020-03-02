CREATE TABLE [dbo].[eAllotmentHotel]
(
[RowID] [bigint] NOT NULL,
[wHotelRid] [bigint] NOT NULL,
[wRoomRid] [bigint] NOT NULL,
[wIsSpecialDate] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAllotmentHotel_wIsSpecialDate] DEFAULT ('N'),
[wStartDate] [date] NOT NULL,
[wEndDate] [date] NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wSeqNo] [int] NOT NULL,
[wCrtDt] [datetime2] NOT NULL,
[wCrtBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL
) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[eAllotmentHotel] ADD CONSTRAINT [PK_eAllotmentHotel] PRIMARY KEY CLUSTERED  ([RowID]) ON [CRM_DATA]
GO

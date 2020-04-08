CREATE TABLE [dbo].[eReqBookingFilterLog]
(
[wUserRid] [bigint] NOT NULL,
[wProgressQty] [int] NOT NULL,
[wExpirationDate] [date] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wAgentCodeIn] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wBookingType] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wReqUser] [bigint] NOT NULL,
[wReqDeptCd] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wReqStatus] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wStartDate] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wEndDate] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wHotelRid] [bigint] NOT NULL
) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[eReqBookingFilterLog] ADD CONSTRAINT [PK__eReqBook__9382D81DB30FF66B] PRIMARY KEY CLUSTERED  ([wUserRid]) ON [CRM_DATA]
GO

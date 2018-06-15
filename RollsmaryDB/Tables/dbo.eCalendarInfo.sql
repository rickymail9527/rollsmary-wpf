CREATE TABLE [dbo].[eCalendarInfo]
(
[RowID] [bigint] NOT NULL,
[wReferRid] [bigint] NULL,
[wAgentCodeIn] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wTitle] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wLocation] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wDate] [date] NOT NULL,
[wStartTime] [datetime2] NOT NULL,
[wEndTime] [datetime2] NOT NULL,
[wRemark] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wUpdby] [bigint] NULL,
[wUpdDt] [datetime2] NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eCalendarInfo] ADD CONSTRAINT [PK_eCalendarInfo] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

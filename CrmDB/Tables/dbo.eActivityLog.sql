CREATE TABLE [dbo].[eActivityLog]
(
[RowID] [bigint] NOT NULL,
[wAction] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wReqAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wBookingRid] [bigint] NOT NULL,
[wCategory] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRemark] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wIsLatest] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eActivityLog_wIsLastest] DEFAULT ('Y'),
[wIsComplete] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eActivityLog_wIsCompelete] DEFAULT ('N'),
[wCrtDt] [datetime2] NOT NULL,
[wCrtBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL
) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[eActivityLog] ADD CONSTRAINT [PK_eActivityLog] PRIMARY KEY CLUSTERED  ([RowID]) ON [CRM_DATA]
GO

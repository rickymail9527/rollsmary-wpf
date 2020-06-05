CREATE TABLE [dbo].[mEventCode]
(
[RowID] [bigint] NOT NULL,
[wEventCode] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCName] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wEName] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRegion] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wStartDt] [date] NULL,
[wEndDt] [date] NULL,
[wYear] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRemark] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCrtDt] [datetime2] NOT NULL,
[wCrtBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL
) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[mEventCode] ADD CONSTRAINT [PK_mEventCode] PRIMARY KEY CLUSTERED  ([RowID]) ON [CRM_DATA]
GO

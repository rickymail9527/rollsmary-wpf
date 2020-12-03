CREATE TABLE [dbo].[mQueryNotification]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wDBName] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wTableName] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wType] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wQueryName] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wObserveCmd] [varchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAnalyseCmd] [varchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wLastRowID] [bigint] NULL,
[wNoticeID] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wExtraCondition] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wLastestUpdateTime] [datetime2] NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mQueryNotification] ADD CONSTRAINT [PK_mQueryNotification] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

CREATE TABLE [dbo].[QueryNotificationV2]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[DBName] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[TableName] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[RecType] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[QueryName] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[ObserveCmd] [varchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[AnalyseCmd] [varchar] (8000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[LatestUpdateTime] [datetime2] NULL,
[LastRowID] [bigint] NULL,
[NoticeID] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[ExtraCondition] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[GroupType] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_QueryNotificationV2_GroupType] DEFAULT (''),
[NoticeByField] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[QueryNotificationV2] ADD CONSTRAINT [PK_mQueryNotificationV2_PitPad] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

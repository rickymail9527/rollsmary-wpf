CREATE TABLE [dbo].[QueryNotification]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[DBName] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[TableName] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[RecType] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[QueryName] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[ObserveCmd] [varchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[AnalyseCmd] [varchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[LastestUpdateTime] [datetime2] NULL,
[LastRowID] [bigint] NULL,
[NoticeID] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[ExtraCondition] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[GroupType] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_QueryNotification_GroupType] DEFAULT ('')
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[QueryNotification] ADD CONSTRAINT [PK_mQueryNotification_PitPad] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

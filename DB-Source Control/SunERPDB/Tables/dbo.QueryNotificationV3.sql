CREATE TABLE [dbo].[QueryNotificationV3]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[DBName] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[TableName] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[RecType] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[QueryName] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[ObserveCmd] [varchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[AnalyseCmd] [varchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[NoticeID] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[ExtraCondition] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF_QueryNotificationV3_ExtraCondition] DEFAULT (''),
[Exchange] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_QueryNotificationV3_Exchange] DEFAULT (''),
[RoutingKey] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_QueryNotificationV3_RoutingKey] DEFAULT (''),
[PollingTimeIntervalMin] [int] NULL,
[PollingTimeIntervalMax] [int] NULL,
[ServiceType] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_QueryNotificationV3_ServiceType] DEFAULT (''),
[AnalyseCmdCriticalValueColumn] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[CriticalValueColumn] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[CriticalValueColumnType] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_QueryNotificationV3_CriticalValueColumnType] DEFAULT (''),
[LatestDatetime2] [datetime2] NOT NULL CONSTRAINT [DF_QueryNotificationV3_LatestDatetime2] DEFAULT ('1900-01-01'),
[LatestBigint] [bigint] NOT NULL CONSTRAINT [DF_QueryNotificationV3_LatestBigint] DEFAULT ((0)),
[MaxMessageCountPerBatch] [int] NULL
)
GO
ALTER TABLE [dbo].[QueryNotificationV3] ADD CONSTRAINT [PK_QueryNotificationV3] PRIMARY KEY CLUSTERED ([RowID])
GO
CREATE UNIQUE NONCLUSTERED INDEX [UI_QueryNotificationV3_01] ON [dbo].[QueryNotificationV3] ([QueryName])
GO

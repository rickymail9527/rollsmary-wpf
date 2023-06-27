CREATE TABLE [dbo].[SupremeQueryNotification]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[DBName] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[TableName] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[RecType] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[QueryName] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[ObserveCmd] [varchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[AnalyseCmd] [varchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[LastestUpdateTime] [datetime2] NULL CONSTRAINT [DF_SupremeQueryNotification_LastestUpdateTime] DEFAULT ('1900-01-01'),
[LastRowID] [bigint] NULL CONSTRAINT [DF_SupremeQueryNotification_LastRowID] DEFAULT ((0)),
[NoticeID] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[ExtraCondition] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF_SupremeQueryNotification_ExtraCondition] DEFAULT (''),
[Exchange] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_SupremeQueryNotification_Exchange] DEFAULT (''),
[RoutingKey] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_SupremeQueryNotification_RoutingKey] DEFAULT (''),
[PollingTimeIntervalMin] [int] NULL,
[PollingTimeIntervalMax] [int] NULL,
[ServiceType] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_SupremeQueryNotification_ServiceType] DEFAULT ('')
)
GO
ALTER TABLE [dbo].[SupremeQueryNotification] ADD CONSTRAINT [PK_SupremeQueryNotification] PRIMARY KEY CLUSTERED ([RowID])
GO

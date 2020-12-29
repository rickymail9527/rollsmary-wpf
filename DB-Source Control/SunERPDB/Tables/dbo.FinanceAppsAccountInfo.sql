CREATE TABLE [dbo].[FinanceAppsAccountInfo]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[CrtTimestamp] [datetime2] NULL,
[DialCode] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tel] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[AgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[ActionType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[ActionStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[RefRid] [bigint] NULL,
[DeviceName] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[DeviceType] [nvarchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[LogoutTimestamp] [datetime2] NULL
)
GO
ALTER TABLE [dbo].[FinanceAppsAccountInfo] ADD CONSTRAINT [PK__FinanceA__FFEE7451286A05CD] PRIMARY KEY CLUSTERED  ([RowID])
GO

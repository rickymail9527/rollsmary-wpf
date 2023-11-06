CREATE TABLE [dbo].[FinanceAppsRefreshToken]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[CrtTimestamp] [datetime2] NOT NULL,
[AppsId] [varchar] (80) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_FinanceAppsRefreshToken_AppsId] DEFAULT (''),
[AgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[DialCode] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[Tel] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS MASKED WITH (FUNCTION = 'partial(1, "X", 0)') NULL,
[TokenUID] [nvarchar] (256) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_FinanceAppsRefreshToken_RecStatus] DEFAULT ('T'),
[UpdDT] [datetime2] NOT NULL,
[HashKey] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_FinanceAppsRefreshToken_HashKey] DEFAULT (''),
[DeviceName] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_FinanceAppsRefreshToken_DeviceName] DEFAULT (N''),
[DeviceType] [nvarchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_FinanceAppsRefreshToken_DeviceType] DEFAULT (N'')
)
GO
ALTER TABLE [dbo].[FinanceAppsRefreshToken] ADD CONSTRAINT [PK_FinanceAppsRefreshToken] PRIMARY KEY CLUSTERED ([RowID])
GO

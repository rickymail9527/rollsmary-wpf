CREATE TABLE [dbo].[FinanceAppsApiReceiveTran]
(
[RowID] [bigint] NOT NULL,
[CrtTimestamp] [datetime2] NOT NULL,
[ApiName] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[CheckKey] [varchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[UUID] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL
)
GO
ALTER TABLE [dbo].[FinanceAppsApiReceiveTran] ADD CONSTRAINT [PK_FinanceAppsApiReceiveTran] PRIMARY KEY CLUSTERED  ([RowID])
GO

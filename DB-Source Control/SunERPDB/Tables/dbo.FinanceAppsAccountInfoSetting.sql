CREATE TABLE [dbo].[FinanceAppsAccountInfoSetting]
(
[AgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[ActionTypes] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[UpdDT] [datetime2] NOT NULL,
[UpdBy] [bigint] NOT NULL
)
GO
ALTER TABLE [dbo].[FinanceAppsAccountInfoSetting] ADD CONSTRAINT [PK_FinanceAppsAccountInfoSetting] PRIMARY KEY CLUSTERED  ([AgentCodeIn])
GO

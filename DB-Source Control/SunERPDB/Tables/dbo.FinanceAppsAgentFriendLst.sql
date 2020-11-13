CREATE TABLE [dbo].[FinanceAppsAgentFriendLst]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[CrtTimestamp] [datetime2] NOT NULL,
[AgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[AgentCodeIn_Friend] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[AgentCName_Friend] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[SysStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL
)
GO
ALTER TABLE [dbo].[FinanceAppsAgentFriendLst] ADD CONSTRAINT [PK__AppsAgen__FFEE745121A39E61] PRIMARY KEY CLUSTERED  ([RowID])
GO

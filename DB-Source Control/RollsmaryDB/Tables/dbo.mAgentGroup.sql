CREATE TABLE [dbo].[mAgentGroup]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wAgentCodeIn_Grp] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mAgentGroup] ADD CONSTRAINT [PK_mAgentGroup] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

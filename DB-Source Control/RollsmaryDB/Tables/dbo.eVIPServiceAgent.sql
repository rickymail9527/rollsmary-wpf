CREATE TABLE [dbo].[eVIPServiceAgent]
(
[RowID] [bigint] NOT NULL,
[wTableRid] [bigint] NOT NULL,
[wTableName] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eVIPServiceAgent] ADD CONSTRAINT [PK_wVIPServiceAgent] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

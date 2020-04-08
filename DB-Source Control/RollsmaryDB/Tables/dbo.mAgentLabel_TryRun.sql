CREATE TABLE [dbo].[mAgentLabel_TryRun]
(
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wLabel] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wSeq] [int] NOT NULL,
[wTextColor] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wBGColor] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wTitle] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mAgentLabel_TryRun] ADD CONSTRAINT [PK__mAgentLa__8C026941F58850DB] PRIMARY KEY CLUSTERED  ([wAgentCodeIn], [wLabel], [wSeq]) ON [OLTP_DFG]
GO

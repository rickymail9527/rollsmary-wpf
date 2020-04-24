CREATE TABLE [dbo].[mAgentPhotoCopyCheck]
(
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCopyed] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mAgentPhotoCopyCheck] ADD CONSTRAINT [mAgentPhotoCopyCheck_pk] PRIMARY KEY CLUSTERED  ([wAgentCodeIn]) ON [OLTP_DFG]
GO

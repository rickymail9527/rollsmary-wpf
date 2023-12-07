CREATE TABLE [dbo].[AgentEncrypted]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[AgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[IDNo] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS MASKED WITH (FUNCTION = 'partial(1, "X", 0)') NULL
) AS NODE
GO
ALTER TABLE [dbo].[AgentEncrypted] ADD CONSTRAINT [PK_AgentEncrypted] PRIMARY KEY CLUSTERED ([RowID])
GO

CREATE TABLE [dbo].[AgentAppAuthTranDtl]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[AuthTranId] [bigint] NOT NULL,
[Msg] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[StartDateTime] [datetime2] NOT NULL
)
GO
ALTER TABLE [dbo].[AgentAppAuthTranDtl] ADD CONSTRAINT [PK_AgentAppAuthTranDtl] PRIMARY KEY CLUSTERED ([RowID])
GO

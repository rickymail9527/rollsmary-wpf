CREATE TABLE [dbo].[AgentAppBioAuthTran]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[DialCode] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[Tel] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[AppId] [varchar] (80) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[PubKey] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL
)
GO
ALTER TABLE [dbo].[AgentAppBioAuthTran] ADD CONSTRAINT [PK_AgentAppBioAuthTran] PRIMARY KEY CLUSTERED ([RowID])
GO

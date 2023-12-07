CREATE TABLE [dbo].[AgentAppUser]
(
[DialCode] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[Tel] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[Password] [nchar] (16) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[Status] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[LoginFailCount] [int] NOT NULL,
[UpdDT] [datetime2] NULL,
[CrtTimestamp] [datetime2] NOT NULL
)
GO
ALTER TABLE [dbo].[AgentAppUser] ADD CONSTRAINT [PK_AgentAppUser] PRIMARY KEY CLUSTERED ([DialCode], [Tel])
GO

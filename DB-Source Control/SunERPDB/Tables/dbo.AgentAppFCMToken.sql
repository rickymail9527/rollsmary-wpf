CREATE TABLE [dbo].[AgentAppFCMToken]
(
[DialCode] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[Tel] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[AppId] [varchar] (80) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[FCMToken] [varchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF_AgentAppFCMToken_UpdDT] DEFAULT ([dbo].[fnUTC8Now]()),
[CrtTimestamp] [datetime2] NOT NULL CONSTRAINT [DF_AgentAppFCMToken_CrtTimestamp] DEFAULT ([dbo].[fnUTC8Now]())
)
GO
ALTER TABLE [dbo].[AgentAppFCMToken] ADD CONSTRAINT [PK_AgentAppFCMToken] PRIMARY KEY CLUSTERED ([DialCode], [Tel], [AppId])
GO

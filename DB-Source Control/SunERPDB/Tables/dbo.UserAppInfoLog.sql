CREATE TABLE [dbo].[UserAppInfoLog]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[CompNo] [int] NOT NULL CONSTRAINT [DF_UserAppInfoLog_CompNo] DEFAULT ((0)),
[CageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_UserAppInfoLog_CageCodeIn] DEFAULT (''),
[CrtTimestamp] [datetime2] NOT NULL CONSTRAINT [DF_UserAppInfoLog_CrtTimestamp] DEFAULT ([dbo].[fnUTC8Now]()),
[UserRID] [bigint] NOT NULL CONSTRAINT [DF_UserAppInfoLog_UserRID] DEFAULT ((0)),
[MacAddress] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_UserAppInfoLog_MacAddress] DEFAULT (''),
[AppName] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_UserAppInfoLog_AppName] DEFAULT (''),
[AppAction] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_UserAppInfoLog_Action] DEFAULT (''),
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_UserAppInfoLog_RecStatus] DEFAULT ('A'),
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF_UserAppInfoLog_UpdDT] DEFAULT ([dbo].[fnUTC8Now]())
)
GO
ALTER TABLE [dbo].[UserAppInfoLog] ADD CONSTRAINT [PK_UserAppInfoLog] PRIMARY KEY CLUSTERED ([RowID])
GO
CREATE NONCLUSTERED INDEX [PI_UserAppInfoLog_01] ON [dbo].[UserAppInfoLog] ([UserRID], [MacAddress], [AppName], [AppAction], [RecStatus])
GO

CREATE TABLE [dbo].[FinAppLoginStatus]
(
[DialCode] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[Tel] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[CrtTimestamp] [datetime2] NOT NULL,
[AppsLoginContinueFailCnt] [int] NOT NULL,
[AppsLastLoginSuccess] [datetime2] NULL,
[AppsLastLoginFail] [datetime2] NULL,
[AppsLastLock] [datetime2] NULL,
[AppsLastLockContinueFailCnt] [int] NOT NULL,
[AppsLastFreeLock] [datetime2] NULL,
[AppsIdLastLogin] [varchar] (80) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[UpdBy] [bigint] NOT NULL,
[UpdDT] [datetime2] NOT NULL,
[AppType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_FinAppLoginStatus_AppType] DEFAULT ('MACAU')
)
GO
ALTER TABLE [dbo].[FinAppLoginStatus] ADD CONSTRAINT [PK_FinAppLoginStatus] PRIMARY KEY CLUSTERED ([DialCode], [Tel], [AppType])
GO

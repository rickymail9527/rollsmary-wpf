CREATE TABLE [dbo].[FinAppLoginInfo]
(
[DialCode] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[Tel] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[CrtTimestamp] [datetime2] NOT NULL,
[AppsPassword] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[AppsPrivatePassword] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_FinAppLoginInfo_AppsPrivatePassword] DEFAULT (''),
[AcceptAgreement] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_FinAppLoginInfo_AcceptAgreement] DEFAULT ('N'),
[NeedAuth] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_FinAppLoginInfo_NeedAuth] DEFAULT ('N'),
[InactiveLogout] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_FinAppLoginInfo_InactiveLogout] DEFAULT ('N'),
[NeedSpecialOTP] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_FinAppLoginInfo_NeedSpecialOTP] DEFAULT ('N'),
[IsActive] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[SysStatus] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_FinAppLoginInfo_SysStatus] DEFAULT ('A'),
[UpdBy] [bigint] NOT NULL,
[UpdDT] [datetime2] NOT NULL
)
GO
ALTER TABLE [dbo].[FinAppLoginInfo] ADD CONSTRAINT [PK_FinAppLoginInfo] PRIMARY KEY CLUSTERED  ([DialCode], [Tel])
GO

CREATE TABLE [dbo].[FinanceAppsApiAuthTran]
(
[RowID] [bigint] NOT NULL,
[RecType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[ProcessType] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_FinanceAppsApiAuthTran_ProcessType] DEFAULT ('‘’'),
[AgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[DialCode] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[Tel] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[AgentCodeIn_Auth] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_FinanceAppsApiAuthTran_AgentCodeIn_Auth] DEFAULT ('‘’'),
[CrtTimestamp] [datetime2] NOT NULL,
[ReferGuid] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[UUID] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[OneTimePassword] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_FinanceAppsApiAuthTran_OneTimePassword] DEFAULT ('‘’'),
[PasswordType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_FinanceAppsApiAuthTran_PasswordType] DEFAULT (''),
[RecStatus] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[FailCnt] [int] NOT NULL CONSTRAINT [DF_FinanceAppsApiAuthTran_FailCnt] DEFAULT ((0)),
[SysFailCnt] [int] NOT NULL CONSTRAINT [DF_FinanceAppsApiAuthTran_SysFailCnt] DEFAULT ((0)),
[ResetOTPCnt] [int] NOT NULL CONSTRAINT [DF_FinanceAppsApiAuthTran_ResetOTPCnt] DEFAULT ((0)),
[IVRFailCnt] [int] NOT NULL CONSTRAINT [DF_FinanceAppsApiAuthTran_IVRFailCnt] DEFAULT ((0)),
[AppType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_FinanceAppsApiAuthTran_AppType] DEFAULT ('MACAU')
)
GO
ALTER TABLE [dbo].[FinanceAppsApiAuthTran] ADD CONSTRAINT [PK_FinanceAppsApiAuthTran] PRIMARY KEY CLUSTERED ([RowID])
GO

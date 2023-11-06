CREATE TABLE [dbo].[SupremeAppAuthSetting]
(
[AppAuthAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_SupremeAppAuthSetting_AgentCodeIn] DEFAULT (''),
[AppAuthDialCode] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_SupremeAppAuthSetting_DialCode] DEFAULT (''),
[AppAuthTel] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_SupremeAppAuthSetting_Tel] DEFAULT (''),
[AuthName] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_SupremeAppAuthSetting_AuthName] DEFAULT (''),
[CrtTimestamp] [datetime2] NOT NULL CONSTRAINT [DF_SupremeAppAuthSetting_CrtTimestamp] DEFAULT ([dbo].[fnUTC8Now]()),
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_SupremeAppAuthSetting_RecStatus] DEFAULT ('A'),
[UpdBy] [bigint] NOT NULL CONSTRAINT [DF_SupremeAppAuthSetting_UpdBy] DEFAULT ((1000000000)),
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF_SupremeAppAuthSetting_UpdDT] DEFAULT ([dbo].[fnUTC8Now]())
)
GO
ALTER TABLE [dbo].[SupremeAppAuthSetting] ADD CONSTRAINT [PK_SupremeAppAuthSetting_1] PRIMARY KEY CLUSTERED ([AppAuthAgentCodeIn], [AppAuthDialCode], [AppAuthTel])
GO

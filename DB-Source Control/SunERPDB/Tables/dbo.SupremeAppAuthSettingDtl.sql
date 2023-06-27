CREATE TABLE [dbo].[SupremeAppAuthSettingDtl]
(
[AppAuthAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[AppAuthDialCode] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[AppAuthTel] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[AgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[DialCode] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[Tel] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_SupremeAppAuthSettingDtl_RecStatus] DEFAULT ('A'),
[UpdBy] [bigint] NOT NULL CONSTRAINT [DF_SupremeAppAuthSettingDtl_UpdBy] DEFAULT ((1000000000)),
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF_SupremeAppAuthSettingDtl_UpdDT] DEFAULT ([dbo].[fnUTC8Now]())
)
GO
ALTER TABLE [dbo].[SupremeAppAuthSettingDtl] ADD CONSTRAINT [PK_SupremeAppAuthSettingDtl] PRIMARY KEY CLUSTERED ([AppAuthAgentCodeIn], [AppAuthDialCode], [AppAuthTel])
GO

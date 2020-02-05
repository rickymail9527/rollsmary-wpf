CREATE TABLE [dbo].[mPerson]
(
[RowID] [bigint] NOT NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCName] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mPerson_wCName] DEFAULT (''),
[wEName] [varchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mPerson_wEName] DEFAULT (''),
[wNickname] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mPerson_wNickname] DEFAULT (''),
[wRole] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wSpeakLangCd] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wWritenLangCd] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wGender] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mPerson_wGender] DEFAULT ('M'),
[wBirthdate] [date] NULL,
[wNationality] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wProvince] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mPerson_wProvince] DEFAULT (''),
[wAddress] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wTelBusiness] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mPerson_wTelBusiness] DEFAULT (''),
[wTelHome] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mPerson_wTelHome] DEFAULT (''),
[wTelOther] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mPerson_wTelOther] DEFAULT (''),
[wRefRID] [bigint] NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCrtDt] [datetime2] NOT NULL,
[wCrtBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL
) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[mPerson] ADD CONSTRAINT [PK_mPerson] PRIMARY KEY CLUSTERED  ([RowID]) ON [CRM_DATA]
GO
CREATE NONCLUSTERED INDEX [PI_mPerson_01] ON [dbo].[mPerson] ([wAgentCodeIn], [wStatus]) ON [CRM_DATA]
GO
EXEC sp_addextendedproperty N'MS_Description', N'[F]Rollsmary.dbo.mAgent.wAgentCodeIn', 'SCHEMA', N'dbo', 'TABLE', N'mPerson', 'COLUMN', N'wAgentCodeIn'
GO
EXEC sp_addextendedproperty N'MS_Description', N'OWNER/AUTH/CLIENT', 'SCHEMA', N'dbo', 'TABLE', N'mPerson', 'COLUMN', N'wRole'
GO

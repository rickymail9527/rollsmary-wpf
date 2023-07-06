CREATE TABLE [dbo].[mPerson]
(
[RowID] [bigint] NOT NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCName] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS MASKED WITH (FUNCTION = 'partial(1, "X", 0)') NOT NULL CONSTRAINT [DF_mPerson_wCName] DEFAULT (''),
[wEName] [varchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS MASKED WITH (FUNCTION = 'partial(1, "X", 0)') NOT NULL CONSTRAINT [DF_mPerson_wEName] DEFAULT (''),
[wNickname] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS MASKED WITH (FUNCTION = 'partial(1, "X", 0)') NOT NULL CONSTRAINT [DF_mPerson_wNickname] DEFAULT (''),
[wRole] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wSpeakLangCd] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wWritenLangCd] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wGender] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mPerson_wGender] DEFAULT ('M'),
[wBirthdate] [date] MASKED WITH (FUNCTION = 'default()') NULL,
[wNationality] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wProvince] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mPerson_wProvince] DEFAULT (''),
[wAddress] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS MASKED WITH (FUNCTION = 'partial(1, "X", 0)') NOT NULL,
[wTelBusiness] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS MASKED WITH (FUNCTION = 'partial(1, "X", 0)') NULL CONSTRAINT [DF_mPerson_wTelBusiness] DEFAULT (''),
[wTelHome] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS MASKED WITH (FUNCTION = 'partial(1, "X", 0)') NULL CONSTRAINT [DF_mPerson_wTelHome] DEFAULT (''),
[wTelOther] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS MASKED WITH (FUNCTION = 'partial(1, "X", 0)') NULL CONSTRAINT [DF_mPerson_wTelOther] DEFAULT (''),
[wRefRID] [bigint] NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCrtDt] [datetime2] NOT NULL,
[wCrtBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL
)
GO
ALTER TABLE [dbo].[mPerson] ADD CONSTRAINT [PK_mPerson] PRIMARY KEY CLUSTERED ([RowID])
GO
CREATE NONCLUSTERED INDEX [PI_mPerson_01] ON [dbo].[mPerson] ([wAgentCodeIn], [wStatus])
GO

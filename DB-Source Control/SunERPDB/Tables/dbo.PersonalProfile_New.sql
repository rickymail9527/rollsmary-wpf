CREATE TABLE [dbo].[PersonalProfile_New]
(
[RowID] [bigint] NOT NULL,
[CName] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PersonalProfile_New_CName] DEFAULT (''),
[NickName] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PersonalProfile_New_NickName] DEFAULT (''),
[Sex] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PersonalProfile_New_Sex] DEFAULT ('M'),
[BloodType] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PersonalProfile_New_BloodType] DEFAULT (''),
[Marriage] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PersonalProfile_New_Marriage] DEFAULT (''),
[Mainhand] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PersonalProfile_New_Mainhand] DEFAULT (''),
[PreferenceContact] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PersonalProfile_New_PreferenceContact] DEFAULT (''),
[Height] [int] NOT NULL CONSTRAINT [DF_PersonalProfile_New_Height] DEFAULT ((0)),
[Weight] [int] NOT NULL CONSTRAINT [DF_PersonalProfile_New_Weight] DEFAULT ((0)),
[ShoeSize] [int] NOT NULL CONSTRAINT [DF_PersonalProfile_New_ShoeSize] DEFAULT ((0)),
[ClotherSize] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PersonalProfile_New_ClotherSize] DEFAULT (''),
[Measurements] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PersonalProfile_New_Measurements] DEFAULT (''),
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PersonalProfile_New_RecStatus] DEFAULT ('A'),
[UpdBy] [bigint] NOT NULL,
[UpdDT] [datetime2] NOT NULL,
[CrtBy] [bigint] NOT NULL,
[CrtTimestamp] [datetime2] NOT NULL,
[BirthDate] [date] NOT NULL CONSTRAINT [D_PersonalProfile_New_BirthDate] DEFAULT ([dbo].[fnUTC8Now]()),
[Nationality] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [D_PersonalProfile_New_Nationality] DEFAULT (''),
[Education] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [D_PersonalProfile_New_Education] DEFAULT (N'')
)
GO
ALTER TABLE [dbo].[PersonalProfile_New] ADD CONSTRAINT [PK_PersonalProfile_New] PRIMARY KEY CLUSTERED ([RowID])
GO

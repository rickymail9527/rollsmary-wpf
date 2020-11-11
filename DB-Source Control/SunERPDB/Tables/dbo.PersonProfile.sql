CREATE TABLE [dbo].[PersonProfile]
(
[RowID] [bigint] NOT NULL,
[CName] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS MASKED WITH (FUNCTION = 'partial(1, "X", 0)') NOT NULL CONSTRAINT [DF_PersonProfile_CName] DEFAULT (''),
[NickName] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS MASKED WITH (FUNCTION = 'partial(1, "X", 0)') NOT NULL CONSTRAINT [DF_PersonProfile_NickName] DEFAULT (''),
[Sex] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PersonProfile_Sex] DEFAULT ('M'),
[BloodType] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PersonProfile_BloodType] DEFAULT (''),
[Marriage] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PersonProfile_Marriage] DEFAULT (''),
[Mainhand] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PersonProfile_Mainhand] DEFAULT (''),
[PreferenceContact] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PersonProfile_PreferenceContact] DEFAULT (''),
[Height] [int] NOT NULL CONSTRAINT [DF_PersonProfile_Height] DEFAULT ((0)),
[Weight] [int] NOT NULL CONSTRAINT [DF_PersonProfile_Weight] DEFAULT ((0)),
[ShoeSize] [int] NOT NULL CONSTRAINT [DF_PersonProfile_ShoeSize] DEFAULT ((0)),
[ClotherSize] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PersonProfile_ClotherSize] DEFAULT (''),
[Measurements] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PersonProfile_Measurements] DEFAULT (''),
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PersonProfile_RecStatus] DEFAULT ('A'),
[UpdBy] [bigint] NOT NULL,
[UpdDT] [datetime2] NOT NULL,
[CrtBy] [bigint] NOT NULL,
[CrtTimestamp] [datetime2] NOT NULL,
[BirthDate] [date] NOT NULL CONSTRAINT [D_PersonProfile_BirthDate] DEFAULT ([dbo].[fnUTC8Now]()),
[Nationality] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [D_PersonProfile_Nationality] DEFAULT (''),
[Education] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [D_PersonProfile_Education] DEFAULT (N'')
)
GO
ALTER TABLE [dbo].[PersonProfile] ADD CONSTRAINT [PK_PersonProfile] PRIMARY KEY CLUSTERED  ([RowID])
GO

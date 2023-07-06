CREATE TABLE [dbo].[PersonProfile_new]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[LastCName] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[FirstCName] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[LastEName] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[FirstEName] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[NickName] [nvarchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[Pinyin] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[Sex] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[BirthDate] [date] NOT NULL,
[IDType] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[Nationality] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[PlaceOfBirth] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[IDNo] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS MASKED WITH (FUNCTION = 'partial(1, "X", 0)') NULL,
[PlaceOfIssue] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[PassptExpiry] [date] NOT NULL,
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[CrtBy] [bigint] NOT NULL,
[CrtTimestamp] [datetime2] NOT NULL,
[UpdBy] [bigint] NOT NULL,
[UpdDT] [datetime2] NOT NULL,
[AuthBy] [bigint] NOT NULL,
[ProvinceCode] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[CityCode] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[CountyCode] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[StreetCode] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[WrittenLang] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[Lang1] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[Lang2] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[RecRemark] [varchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[PermanentCounty] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[PermanentCity] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[InternalRemark] [varchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL
) AS NODE
GO
ALTER TABLE [dbo].[PersonProfile_new] ADD CONSTRAINT [PK_PersonProfile_new] PRIMARY KEY CLUSTERED ([RowID])
GO

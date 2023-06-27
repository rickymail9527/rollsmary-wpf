CREATE TABLE [dbo].[TelebetCompSet]
(
[ZoneCD] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[CompNo] [int] NOT NULL,
[CageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[TelebetChipCode] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL DEFAULT (''),
[EasyBetChipCode] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL DEFAULT ('')
)
GO
ALTER TABLE [dbo].[TelebetCompSet] ADD CONSTRAINT [PK_TelebetCompSet_1] PRIMARY KEY CLUSTERED ([ZoneCD], [CompNo], [CageCodeIn])
GO

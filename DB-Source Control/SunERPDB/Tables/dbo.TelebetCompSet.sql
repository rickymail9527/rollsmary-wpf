CREATE TABLE [dbo].[TelebetCompSet]
(
[ZoneCD] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[CompNo] [int] NOT NULL,
[CageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[TelebetChipCode] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__TelebetCo__Telbe__4E546D01] DEFAULT (''),
[EasyBetChipCode] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__TelebetCo__EasyB__4F48913A] DEFAULT ('')
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[TelebetCompSet] ADD CONSTRAINT [PK_TelebetCompSet_1] PRIMARY KEY CLUSTERED  ([ZoneCD], [CompNo], [CageCodeIn]) ON [OLTP_DFG]
GO
EXEC sp_addextendedproperty N'ms_description', N'與SCM 對於場館的參照', 'SCHEMA', N'dbo', 'TABLE', N'TelebetCompSet', NULL, NULL
GO

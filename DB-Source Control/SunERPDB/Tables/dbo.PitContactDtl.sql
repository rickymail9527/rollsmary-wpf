CREATE TABLE [dbo].[PitContactDtl]
(
[RowID] [bigint] NOT NULL CONSTRAINT [DF_PitContactDtl_RowID] DEFAULT ((0)),
[PitContactRID] [bigint] NOT NULL CONSTRAINT [DF_PitContactDtl_PitContactRID] DEFAULT ((0)),
[RecType] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PitContactDtl_ContactCategory] DEFAULT (''),
[ContactValue] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PitContactDtl_RecStatus] DEFAULT (''),
[UpdBy] [bigint] NOT NULL CONSTRAINT [DF_PitContactDtl_UpdBy] DEFAULT ((0)),
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF_PitContactDtl_UpdDT] DEFAULT ([dbo].[fnUTC8Now]()),
[ItemCode] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PitContactDtl_ItemCode] DEFAULT ('')
)
GO
ALTER TABLE [dbo].[PitContactDtl] ADD CONSTRAINT [PK_PitContactDtl] PRIMARY KEY CLUSTERED  ([RowID])
GO

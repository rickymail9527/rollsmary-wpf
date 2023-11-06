CREATE TABLE [dbo].[SupremeContactUsDtl]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[ContactRid] [bigint] NOT NULL CONSTRAINT [DF_SupremeContactUsDtl_ContactRid] DEFAULT ((0)),
[CrtTimestamp] [datetime2] NOT NULL CONSTRAINT [DF_SupremeContactUsDtl_CrtTimestamp] DEFAULT ([dbo].[fnUTC8Now]()),
[LangCode] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_SupremeContactUsDtl_LangCode] DEFAULT (''),
[ContactName] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_SupremeContactUsDtl_ContactName] DEFAULT (''),
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_SupremeContactUsDtl_RecStatus] DEFAULT ('A'),
[UpdBy] [bigint] NOT NULL CONSTRAINT [DF_SupremeContactUsDtl_UpdBy] DEFAULT ((1000000000)),
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF_SupremeContactUsDtl_UpdDT] DEFAULT ([dbo].[fnUTC8Now]())
)
GO
ALTER TABLE [dbo].[SupremeContactUsDtl] ADD CONSTRAINT [PK_SupremeContactUsDtl] PRIMARY KEY CLUSTERED ([RowID])
GO

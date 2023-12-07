CREATE TABLE [dbo].[mCountryDtl]
(
[RowID] [bigint] NOT NULL,
[wCountryDtlCode] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mCountryDtl_wCountryDtlCode] DEFAULT (''),
[wRefRID] [bigint] NOT NULL,
[wCName] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mCountryD__wCNam__43477112] DEFAULT (''),
[wCSuffix] [nvarchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mCountryDtl_wCSuffix] DEFAULT (''),
[wEName] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mCountryD__wENam__443B954B] DEFAULT (''),
[wLevel] [int] NOT NULL
)
GO
ALTER TABLE [dbo].[mCountryDtl] ADD CONSTRAINT [PK__mCountry__FFEE74516F594ED3] PRIMARY KEY CLUSTERED ([RowID])
GO
CREATE NONCLUSTERED INDEX [PI_mCountryDtl_01] ON [dbo].[mCountryDtl] ([wCountryDtlCode]) INCLUDE ([wCName], [wCSuffix])
GO
CREATE NONCLUSTERED INDEX [PI_mCountryDtl_02] ON [dbo].[mCountryDtl] ([wRefRID], [wLevel])
GO

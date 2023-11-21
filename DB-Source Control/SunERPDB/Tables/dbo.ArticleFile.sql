CREATE TABLE [dbo].[ArticleFile]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[ArticleRID] [bigint] NOT NULL,
[LangCode] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_ArticleFile_LangCode] DEFAULT (''),
[DocName] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[FileSize] [int] NOT NULL,
[FileType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[FileCategory] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[Ordinal] [int] NOT NULL CONSTRAINT [DF_ArticleFile_Ordinal] DEFAULT ((1)),
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_ArticleFile_RecStatus] DEFAULT ('A'),
[UpdBy] [bigint] NOT NULL CONSTRAINT [DF_ArticleFile_UpdBy] DEFAULT ((1000000000)),
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF_ArticleFile_UpdDT] DEFAULT ([dbo].[fnUTC8Now]())
)
GO
ALTER TABLE [dbo].[ArticleFile] ADD CONSTRAINT [PK_ArticleFile] PRIMARY KEY CLUSTERED ([RowID])
GO

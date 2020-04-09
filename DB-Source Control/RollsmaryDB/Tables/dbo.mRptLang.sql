CREATE TABLE [dbo].[mRptLang]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wType] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wLang] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wFieldName] [varchar] (25) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wItemDesc] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wValue] [nvarchar] (250) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wFontName] [nvarchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wFontSize] [int] NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mRptLang] ADD CONSTRAINT [PK_mRptLang] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [idx_Type_Lang_FieldName] ON [dbo].[mRptLang] ([wType], [wLang], [wFieldName]) ON [OLTP_DFG]
GO

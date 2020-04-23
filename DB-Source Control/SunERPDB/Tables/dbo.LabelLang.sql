CREATE TABLE [dbo].[LabelLang]
(
[LabelCode] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[Lang] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[LabelTitle] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[LabelLang] ADD CONSTRAINT [LabelLang_pk] PRIMARY KEY CLUSTERED  ([LabelCode], [Lang]) ON [OLTP_DFG]
GO

CREATE TABLE [dbo].[mLookUpLang]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wType] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCode] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wTitle] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wLang] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[mLookUpLang] ADD CONSTRAINT [PK_mLookUpLang] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [PI_mLookUpLang01] ON [dbo].[mLookUpLang] ([wType], [wCode], [wLang]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO

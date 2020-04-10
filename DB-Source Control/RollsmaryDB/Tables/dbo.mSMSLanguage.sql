CREATE TABLE [dbo].[mSMSLanguage]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wItemCode] [varchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wLangCode] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wDesc] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wMessage] [nvarchar] (3000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wTemplateType] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wMessageType] [int] NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mSMSLanguage] ADD CONSTRAINT [PK__mSMSLang__FFEE7450008F1E16] PRIMARY KEY NONCLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
CREATE CLUSTERED INDEX [IdxC_mSMSLanguage_01_wItemCode_wLang] ON [dbo].[mSMSLanguage] ([wItemCode], [wLangCode]) ON [OLTP_DFG]
GO

CREATE TABLE [dbo].[mSMSLexL3_Test]
(
[RowID] [bigint] NOT NULL,
[wSMSLex3Id] [int] NULL,
[wTemplateType] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wLang] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wRecipientType] [int] NULL,
[wTemplateName] [nvarchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wTemplateDesc] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wValue] [nvarchar] (3000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
)
GO
ALTER TABLE [dbo].[mSMSLexL3_Test] ADD CONSTRAINT [PK_mSMSLexL3_Test] PRIMARY KEY CLUSTERED ([RowID])
GO

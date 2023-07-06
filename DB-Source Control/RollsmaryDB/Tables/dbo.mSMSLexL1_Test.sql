CREATE TABLE [dbo].[mSMSLexL1_Test]
(
[RowID] [bigint] NOT NULL,
[wSMSLex1Id] [int] NULL,
[wTemplateType] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wLang] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wRecipientType] [int] NULL,
[wTemplateDesc] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wTemplateValue] [nvarchar] (4000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
)
GO
ALTER TABLE [dbo].[mSMSLexL1_Test] ADD CONSTRAINT [PK_mSMSLexL1_Test] PRIMARY KEY CLUSTERED ([RowID])
GO

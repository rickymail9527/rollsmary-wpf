CREATE TABLE [test].[mSMSLexL1]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wSMSLex1Id] [int] NULL,
[wTemplateType] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wLang] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wRecipientType] [int] NULL,
[wTemplateDesc] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wTemplateValue] [nvarchar] (4000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [PRIMARY]
GO
ALTER TABLE [test].[mSMSLexL1] ADD CONSTRAINT [PK_mSMSLexL1] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO
EXEC sp_addextendedproperty N'MS_Description', N'5 - 
6 - AGENT', 'SCHEMA', N'test', 'TABLE', N'mSMSLexL1', 'COLUMN', N'wRecipientType'
GO

CREATE TABLE [dbo].[mSMSLexL2]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wSMSLex2Id] [int] NULL,
[wTemplateType] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wLang] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wRecipientType] [int] NULL,
[wTemplateName] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wPreCondition] [nvarchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wIfCondition] [nvarchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wIfTrueTemplateValue] [nvarchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wIfFalseTemplateValue] [nvarchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wL2FunctionCall] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wL3FormatCode] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wPostPrependText] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wPostAppendText] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wRemarks] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wIfTrueTemplateFunctionCall] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wIfFalseTemplateFunctionCall] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wFinalTemplateFunctionCall] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mSMSLexL2] ADD CONSTRAINT [PK_mSMSLexL2] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [PI_mSMSLexL201] ON [dbo].[mSMSLexL2] ([wTemplateType]) INCLUDE ([wLang], [wRecipientType]) ON [OLTP_IFG]
GO

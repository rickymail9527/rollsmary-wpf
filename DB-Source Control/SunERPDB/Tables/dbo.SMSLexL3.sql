CREATE TABLE [dbo].[SMSLexL3]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wSMSLex3Id] [int] NULL,
[wTemplateType] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wLang] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wRecipientType] [int] NULL,
[wTemplateName] [nvarchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wTemplateDesc] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wValue] [nvarchar] (3000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[SMSLexL3] ADD CONSTRAINT [PK_SMSLexL3] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

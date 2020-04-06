CREATE TABLE [test].[SMSLexL1]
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
ALTER TABLE [test].[SMSLexL1] ADD CONSTRAINT [PK_SMSLexL1] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO

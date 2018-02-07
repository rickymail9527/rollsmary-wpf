CREATE TABLE [dbo].[mSMSLexL1] (
    [RowID]          BIGINT          IDENTITY (1, 1) NOT NULL,
    [wSMSLex1Id]     INT             NULL,
    [wTemplateType]  VARCHAR (50)    NULL,
    [wLang]          VARCHAR (10)    NULL,
    [wRecipientType] INT             NULL,
    [wTemplateDesc]  NVARCHAR (100)  NULL,
    [wTemplateValue] NVARCHAR (4000) NULL,
    CONSTRAINT [PK_mSMSLexL1] PRIMARY KEY CLUSTERED ([RowID] ASC)
);






GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'5 - 
6 - AGENT', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mSMSLexL1', @level2type = N'COLUMN', @level2name = N'wRecipientType';


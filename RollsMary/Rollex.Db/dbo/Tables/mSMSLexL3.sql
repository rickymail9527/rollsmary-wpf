CREATE TABLE [dbo].[mSMSLexL3] (
    [RowID]          BIGINT          IDENTITY (1, 1) NOT NULL,
    [wSMSLex3Id]     INT             NULL,
    [wTemplateType]  VARCHAR (50)    NULL,
    [wLang]          VARCHAR (10)    NULL,
    [wRecipientType] INT             NULL,
    [wTemplateName]  NVARCHAR (40)   NULL,
    [wTemplateDesc]  NVARCHAR (100)  NULL,
    [wValue]         NVARCHAR (3000) NULL,
    CONSTRAINT [PK_mSMSLexL3] PRIMARY KEY CLUSTERED ([RowID] ASC)
);




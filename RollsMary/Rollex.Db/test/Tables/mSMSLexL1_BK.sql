CREATE TABLE [test].[mSMSLexL1_BK] (
    [RowID]          BIGINT          IDENTITY (1, 1) NOT NULL,
    [wSMSLex1Id]     INT             NULL,
    [wTemplateType]  VARCHAR (50)    NULL,
    [wLang]          VARCHAR (10)    NULL,
    [wRecipientType] INT             NULL,
    [wTemplateDesc]  NVARCHAR (100)  NULL,
    [wTemplateValue] NVARCHAR (4000) NULL,
    [wCurrDateTime]  DATETIME2 (7)   NULL,
    CONSTRAINT [PK_mSMSLexL1] PRIMARY KEY CLUSTERED ([RowID] ASC)
);


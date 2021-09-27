CREATE TABLE [test].[mSMSLexL2_CareyBK] (
    [RowID]                        BIGINT          IDENTITY (1, 1) NOT NULL,
    [wSMSLex2Id]                   INT             NULL,
    [wTemplateType]                VARCHAR (50)    NULL,
    [wLang]                        VARCHAR (10)    NULL,
    [wRecipientType]               INT             NULL,
    [wTemplateName]                VARCHAR (50)    NULL,
    [wPreCondition]                NVARCHAR (1000) NULL,
    [wIfCondition]                 NVARCHAR (1000) NULL,
    [wIfTrueTemplateValue]         NVARCHAR (1000) NULL,
    [wIfFalseTemplateValue]        NVARCHAR (1000) NULL,
    [wL2FunctionCall]              NVARCHAR (500)  NULL,
    [wL3FormatCode]                NVARCHAR (100)  NULL,
    [wPostPrependText]             NVARCHAR (50)   NULL,
    [wPostAppendText]              NVARCHAR (50)   NULL,
    [wRemarks]                     NVARCHAR (200)  NULL,
    [wIfTrueTemplateFunctionCall]  NVARCHAR (200)  NULL,
    [wIfFalseTemplateFunctionCall] NVARCHAR (200)  NULL,
    [wFinalTemplateFunctionCall]   NVARCHAR (200)  NULL,
    CONSTRAINT [PK_mSMSLexL2_CareyBK] PRIMARY KEY CLUSTERED ([RowID] ASC)
);


CREATE TABLE [dbo].[mSMSLanguage] (
    [RowID]         BIGINT          IDENTITY (1, 1) NOT NULL,
    [wItemCode]     VARCHAR (40)    NULL,
    [wLangCode]     VARCHAR (50)    NULL,
    [wDesc]         NVARCHAR (100)  NULL,
    [wMessage]      NVARCHAR (3000) NULL,
    [wTemplateType] VARCHAR (50)    NULL,
    [wMessageType]  INT             NULL,
    CONSTRAINT [PK__mSMSLang__FFEE7450008F1E16] PRIMARY KEY NONCLUSTERED ([RowID] ASC)
);






GO
CREATE CLUSTERED INDEX [IdxC_mSMSLanguage_01_wItemCode_wLang]
    ON [dbo].[mSMSLanguage]([wItemCode] ASC, [wLangCode] ASC);


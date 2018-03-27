CREATE TABLE [test].[mSMSLanguage_BK] (
    [RowID]         BIGINT          IDENTITY (1, 1) NOT NULL,
    [wItemCode]     NVARCHAR (40)   NULL,
    [wLangCode]     NVARCHAR (50)   NULL,
    [wDesc]         NVARCHAR (100)  NULL,
    [wMessage]      NVARCHAR (3000) NULL,
    [wTemplateType] NVARCHAR (50)   NULL,
    [wMessageType]  INT             NULL,
    [wCurDateTime]  DATETIME2 (7)   NULL,
    PRIMARY KEY NONCLUSTERED ([RowID] ASC)
);






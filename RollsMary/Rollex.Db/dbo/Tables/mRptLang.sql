CREATE TABLE [dbo].[mRptLang] (
    [RowID]      BIGINT         IDENTITY (1, 1) NOT NULL,
    [wType]      VARCHAR (30)   NULL,
    [wLang]      VARCHAR (5)    NULL,
    [wFieldName] VARCHAR (25)   NULL,
    [wItemDesc]  NVARCHAR (20)  NULL,
    [wValue]     NVARCHAR (250) NULL,
    [wFontName]  NVARCHAR (20)  NULL,
    [wFontSize]  INT            NULL,
    CONSTRAINT [PK_mRptLang] PRIMARY KEY CLUSTERED ([RowID] ASC)
);






GO
CREATE NONCLUSTERED INDEX [idx_Type_Lang_FieldName]
    ON [dbo].[mRptLang]([wType] ASC, [wLang] ASC, [wFieldName] ASC);


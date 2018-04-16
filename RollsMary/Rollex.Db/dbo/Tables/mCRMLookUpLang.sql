CREATE TABLE [dbo].[mCRMLookUpLang] (
    [RowID]  BIGINT        IDENTITY (1, 1) NOT NULL,
    [wType]  VARCHAR (15)  NOT NULL,
    [wCode]  VARCHAR (15)  NOT NULL,
    [wTitle] NVARCHAR (50) NOT NULL,
    [wLang]  VARCHAR (10)  NOT NULL,
    CONSTRAINT [PK_mCRMLookUpLang] PRIMARY KEY CLUSTERED ([RowID] ASC)
);




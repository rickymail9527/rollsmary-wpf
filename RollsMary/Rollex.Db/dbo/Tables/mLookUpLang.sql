CREATE TABLE [dbo].[mLookUpLang] (
    [RowID]  BIGINT        IDENTITY (1, 1) NOT NULL,
    [wType]  VARCHAR (50)  NULL,
    [wCode]  VARCHAR (50)  NULL,
    [wTitle] NVARCHAR (50) NULL,
    [wLang]  VARCHAR (10)  NULL,
    CONSTRAINT [PK_mLookUpLang] PRIMARY KEY CLUSTERED ([RowID] ASC) ON [PRIMARY]
);






GO
CREATE NONCLUSTERED INDEX [PI_mLookUpLang01]
    ON [dbo].[mLookUpLang]([wType] ASC, [wCode] ASC, [wLang] ASC)
    ON [PRIMARY];


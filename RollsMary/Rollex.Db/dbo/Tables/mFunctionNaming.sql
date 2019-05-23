CREATE TABLE [dbo].[mFunctionNaming] (
    [RowID]  BIGINT          IDENTITY (1, 1) NOT NULL,
    [wCode]  VARCHAR (100)   NULL,
    [wCName] NVARCHAR (1000) NULL,
    CONSTRAINT [PK_mFunctionNaming] PRIMARY KEY CLUSTERED ([RowID] ASC)
);




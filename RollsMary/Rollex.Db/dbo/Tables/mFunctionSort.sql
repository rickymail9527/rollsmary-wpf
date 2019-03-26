CREATE TABLE [dbo].[mFunctionSort] (
    [RowID]          BIGINT        IDENTITY (1, 1) NOT NULL,
    [wFunctionCd]    VARCHAR (40)  NOT NULL,
    [wDataType]      VARCHAR (50)  NOT NULL,
    [wDefaultSort]   VARCHAR (500) NOT NULL,
    [wAvailableSort] VARCHAR (500) CONSTRAINT [DF_mFunctionSort_wAvailableSort] DEFAULT ('') NOT NULL,
    CONSTRAINT [PK_mFunctionSort] PRIMARY KEY CLUSTERED ([RowID] ASC)
);




CREATE TABLE [dbo].[mDomain] (
    [RowID]   BIGINT        IDENTITY (1, 1) NOT NULL,
    [wDomain] VARCHAR (30)  NOT NULL,
    [wGUID]   VARCHAR (100) NOT NULL,
    CONSTRAINT [PK_mDomain] PRIMARY KEY CLUSTERED ([RowID] ASC)
);


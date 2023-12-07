CREATE TABLE [dbo].[mTranLogTable] (
    [RowID]     INT           IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [wDataCode] VARCHAR (20)  NOT NULL,
    [wCName]    NVARCHAR (50) NULL,
    [wEName]    NVARCHAR (50) NULL,
    [wSort]     VARCHAR (50)  NULL,
    CONSTRAINT [PK_mTranLogTable] PRIMARY KEY CLUSTERED ([RowID] ASC)
);


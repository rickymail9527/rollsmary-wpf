CREATE TABLE [dbo].[SysTable] (
    [RowID]      INT             IDENTITY (1, 1) NOT NULL,
    [wItemCode]  VARCHAR (20)    NULL,
    [wItemDesc]  NVARCHAR (50)   NULL,
    [wValueText] NVARCHAR (50)   NULL,
    [wValueNum]  DECIMAL (18, 6) NULL,
    CONSTRAINT [PK_SysTable] PRIMARY KEY CLUSTERED ([RowID] ASC)
);


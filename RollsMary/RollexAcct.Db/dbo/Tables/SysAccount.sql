CREATE TABLE [dbo].[SysAccount] (
    [RowID]        INT           IDENTITY (1, 1) NOT NULL,
    [wSysAcctCode] VARCHAR (25)  NULL,
    [wSysAcctDesc] NVARCHAR (50) NULL,
    [wAcctCode]    VARCHAR (25)  NULL,
    CONSTRAINT [PK_SysAccount] PRIMARY KEY CLUSTERED ([RowID] ASC)
);


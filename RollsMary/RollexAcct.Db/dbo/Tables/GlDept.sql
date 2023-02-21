CREATE TABLE [dbo].[GlDept] (
    [RowID]      BIGINT        IDENTITY (1, 1) NOT NULL,
    [wDeptCode]  VARCHAR (25)  NULL,
    [wDeptName]  NVARCHAR (50) NULL,
    [wUpdBy]     BIGINT        NULL,
    [wUpdDt]     DATETIME      NULL,
    [wOrdering]  INT           NULL,
    [wDeptEName] NVARCHAR (50) NULL,
    CONSTRAINT [PK__GlDept__FFEE745183011CE4] PRIMARY KEY CLUSTERED ([RowID] ASC)
);




CREATE TABLE [dbo].[SysErrorLog] (
    [RowID]        BIGINT         IDENTITY (1, 1) NOT NULL,
    [wCurDateTime] DATETIME       NULL,
    [wFormID]      NVARCHAR (30)  NULL,
    [wError]       NVARCHAR (MAX) NULL,
    CONSTRAINT [PK_eErrorLog2] PRIMARY KEY CLUSTERED ([RowID] ASC)
);


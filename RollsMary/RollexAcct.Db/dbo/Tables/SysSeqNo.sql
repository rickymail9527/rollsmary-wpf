CREATE TABLE [dbo].[SysSeqNo] (
    [RowID]     INT          IDENTITY (1, 1) NOT NULL,
    [wItemCode] VARCHAR (50) NULL,
    [wSeqNo]    BIGINT       NULL,
    CONSTRAINT [PK_SysSeqNo] PRIMARY KEY CLUSTERED ([RowID] ASC)
);


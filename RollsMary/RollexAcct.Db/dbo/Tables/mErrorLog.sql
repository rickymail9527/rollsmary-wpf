CREATE TABLE [dbo].[mErrorLog] (
    [RowID]  INT           IDENTITY (1, 1) NOT NULL,
    [eDocNo] NVARCHAR (30) NULL,
    [eDesc]  NTEXT         NULL,
    CONSTRAINT [PK__mErrorLo__FFEE7451F64A20AF] PRIMARY KEY CLUSTERED ([RowID] ASC)
);


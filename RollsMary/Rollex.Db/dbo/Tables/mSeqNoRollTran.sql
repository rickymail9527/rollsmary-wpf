CREATE TABLE [dbo].[mSeqNoRollTran] (
    [RowID]      INT          IDENTITY (1, 1) NOT NULL,
    [wCompNo]    INT          NOT NULL,
    [wTableCode] VARCHAR (50) NULL,
    [wSeqNo]     BIGINT       NOT NULL,
    CONSTRAINT [PK__mSeqNoRollTran] PRIMARY KEY CLUSTERED ([RowID] ASC),
    CONSTRAINT [UC_mSeqNoRollTran_wCompNo_wTableCode] UNIQUE NONCLUSTERED ([wCompNo] ASC, [wTableCode] ASC)
);


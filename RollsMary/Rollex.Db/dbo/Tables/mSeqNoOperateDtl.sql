CREATE TABLE [dbo].[mSeqNoOperateDtl] (
    [RowID]   BIGINT IDENTITY (1, 1) NOT NULL,
    [wDate]   DATE   NULL,
    [wSeqNo]  INT    DEFAULT ((1)) NOT NULL,
    [wCompNo] INT    NULL,
    CONSTRAINT [mSeqNoOperateDtl_pk] PRIMARY KEY CLUSTERED ([RowID] ASC) WITH (DATA_COMPRESSION = PAGE)
);














GO

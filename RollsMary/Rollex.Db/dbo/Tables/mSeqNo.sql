CREATE TABLE [dbo].[mSeqNo] (
    [RowID]      INT          IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [wCompNo]    INT          CONSTRAINT [DF__mSeqNo__wCompNo__0CBAE877] DEFAULT ((0)) NOT NULL,
    [wTableCode] VARCHAR (50) CONSTRAINT [DF__mSeqNo__wTableCo__0DAF0CB0] DEFAULT ('') NULL,
    [wSeqNo]     BIGINT       CONSTRAINT [DF__mSeqNo__wSeqNo__0EA330E9] DEFAULT ((0)) NOT NULL,
    [wPrefix]    VARCHAR (5)  NULL,
    CONSTRAINT [PK__mSeqNo__0BC6C43E] PRIMARY KEY NONCLUSTERED ([RowID] ASC)
);








GO
CREATE CLUSTERED INDEX [PI_mSeqNo01]
    ON [dbo].[mSeqNo]([wCompNo] ASC, [wTableCode] ASC) WITH (ALLOW_PAGE_LOCKS = OFF);


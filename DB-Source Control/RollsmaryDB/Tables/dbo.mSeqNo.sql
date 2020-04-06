CREATE TABLE [dbo].[mSeqNo]
(
[RowID] [int] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[wCompNo] [int] NOT NULL CONSTRAINT [DF__mSeqNo__wCompNo__0CBAE877] DEFAULT ((0)),
[wTableCode] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__mSeqNo__wTableCo__0DAF0CB0] DEFAULT (''),
[wSeqNo] [bigint] NOT NULL CONSTRAINT [DF__mSeqNo__wSeqNo__0EA330E9] DEFAULT ((0)),
[wPrefix] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wYear] [varchar] (4) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wMth] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wDay] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[mSeqNo] ADD CONSTRAINT [PK__mSeqNo__0BC6C43E] PRIMARY KEY NONCLUSTERED  ([RowID]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE CLUSTERED INDEX [PI_mSeqNo01] ON [dbo].[mSeqNo] ([wCompNo], [wTableCode]) WITH (ALLOW_PAGE_LOCKS=OFF) ON [PRIMARY]
GO

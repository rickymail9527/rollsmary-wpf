CREATE TABLE [dbo].[mSeqNo]
(
[RowID] [int] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[wCompNo] [int] NOT NULL CONSTRAINT [DF__mSeqNo__wCompNo__2A37D373] DEFAULT ((0)),
[wTableCode] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__mSeqNo__wTableCo__2B2BF7AC] DEFAULT (''),
[wSeqNo] [bigint] NOT NULL CONSTRAINT [DF__mSeqNo__wSeqNo__2C201BE5] DEFAULT ((0)),
[wPrefix] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wYear] [varchar] (4) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wMth] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wDay] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mSeqNo] ADD CONSTRAINT [PK__mSeqNo__0BC6C43E] PRIMARY KEY NONCLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
CREATE CLUSTERED INDEX [PI_mSeqNo01] ON [dbo].[mSeqNo] ([wCompNo], [wTableCode]) WITH (ALLOW_PAGE_LOCKS=OFF) ON [OLTP_DFG]
GO

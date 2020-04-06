CREATE TABLE [dbo].[PokerNewsGroup]
(
[RowID] [bigint] NOT NULL CONSTRAINT [D_PokerNewsGroup_RowID] DEFAULT ((0)),
[PokerNewsRID] [bigint] NOT NULL,
[RecGroup] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PokerNewsGroup_RecStatus] DEFAULT ('A'),
[UpdBy] [bigint] NOT NULL CONSTRAINT [DF_PokerNewsGroup_UpdBy] DEFAULT ((0)),
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF_PokerNewsGroup_UpdDT] DEFAULT (getdate()),
[CrtBy] [bigint] NOT NULL CONSTRAINT [DF_PokerNewsGroup_CrtBy] DEFAULT ((0)),
[CrtTimestamp] [datetime2] NOT NULL CONSTRAINT [DF_PokerNewsGroup_CrtTimestamp] DEFAULT (getdate())
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[PokerNewsGroup] ADD CONSTRAINT [PK_PokerNewsGroup] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

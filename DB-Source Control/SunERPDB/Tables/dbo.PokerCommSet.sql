CREATE TABLE [dbo].[PokerCommSet]
(
[RowID] [bigint] NOT NULL,
[AgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[CommRate] [numeric] (12, 6) NOT NULL,
[YearMth] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[UpdBy] [bigint] NOT NULL,
[UpdDT] [datetime2] NOT NULL,
[CrtBy] [bigint] NOT NULL,
[CrtTimestamp] [datetime2] NOT NULL,
[DefalultDownLvlCommRate] [numeric] (12, 6) NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[PokerCommSet] ADD CONSTRAINT [PK_PokerCommSet] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

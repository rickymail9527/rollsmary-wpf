CREATE TABLE [dbo].[PokerSettlementTranDtl]
(
[RowID] [bigint] NOT NULL,
[PokerAgentRollRID] [bigint] NOT NULL,
[AgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[SettleType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[PokerInsTranRID] [bigint] NOT NULL,
[Amount] [numeric] (18, 4) NOT NULL,
[CrtBy] [bigint] NOT NULL,
[CrtTimestamp] [datetime2] NOT NULL,
[UpdBy] [bigint] NOT NULL,
[UpdDT] [datetime2] NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[PokerSettlementTranDtl] ADD CONSTRAINT [PK_PokerSettlementTranDtl] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

CREATE TABLE [dbo].[PokerSettlementTran]
(
[RowID] [bigint] NOT NULL,
[PokerAgentRollRID] [bigint] NOT NULL,
[AgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[CommissionAmt] [numeric] (18, 4) NOT NULL,
[InsuranceWLAmt] [numeric] (18, 4) NOT NULL,
[TotalAmt] [numeric] (18, 4) NOT NULL,
[UpdBy] [bigint] NOT NULL,
[UpdDT] [datetime2] NOT NULL,
[CrtBy] [bigint] NOT NULL,
[CrtTimestamp] [datetime2] NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[PokerSettlementTran] ADD CONSTRAINT [PK_PokerSettlementTran] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

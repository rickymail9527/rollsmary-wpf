CREATE TABLE [dbo].[PokerInsuranceRatio]
(
[PokerInsTranRID] [bigint] NOT NULL,
[AgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[Ratio] [numeric] (12, 6) NOT NULL,
[UpdBy] [bigint] NOT NULL,
[UpdDT] [datetime2] NOT NULL,
[CrtBy] [bigint] NOT NULL,
[CrtTimestamp] [datetime2] NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[PokerInsuranceRatio] ADD CONSTRAINT [PK_PokerInsuranceRatio] PRIMARY KEY CLUSTERED  ([PokerInsTranRID], [AgentCodeIn]) ON [OLTP_DFG]
GO

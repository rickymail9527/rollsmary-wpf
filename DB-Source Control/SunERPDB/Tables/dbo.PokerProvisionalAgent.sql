CREATE TABLE [dbo].[PokerProvisionalAgent]
(
[RowID] [bigint] NOT NULL,
[AgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[PokerBetLimitRID] [bigint] NOT NULL,
[ProvisionalDate] [date] NOT NULL,
[PokerGameType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[UpdBy] [bigint] NOT NULL,
[UpdDT] [datetime2] NOT NULL,
[CrtBy] [bigint] NOT NULL,
[CrtTimestamp] [datetime2] NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[PokerProvisionalAgent] ADD CONSTRAINT [PK_PokerProvisionalAgent] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

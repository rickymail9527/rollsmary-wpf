CREATE TABLE [dbo].[PokerLevel]
(
[RowID] [bigint] NOT NULL,
[AgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[RecExp] [bigint] NOT NULL,
[RecLevel] [int] NOT NULL,
[Ranking] [int] NOT NULL,
[LastRank] [int] NOT NULL,
[TotalGame] [int] NOT NULL,
[TotalCompetition] [int] NOT NULL,
[TotalWin] [int] NOT NULL,
[TotalLoss] [int] NOT NULL,
[VPIP] [numeric] (18, 4) NULL,
[PFR] [numeric] (18, 4) NULL,
[AG] [numeric] (18, 4) NULL,
[AvgBetUnit] [numeric] (18, 4) NULL,
[AvgEngagedTime] [numeric] (18, 4) NULL,
[MedalsNum] [int] NOT NULL,
[UpdBy] [bigint] NOT NULL,
[UpdDT] [datetime2] NOT NULL,
[CrtBy] [bigint] NOT NULL,
[CrtTimestamp] [datetime2] NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[PokerLevel] ADD CONSTRAINT [PK_PokerLevel] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

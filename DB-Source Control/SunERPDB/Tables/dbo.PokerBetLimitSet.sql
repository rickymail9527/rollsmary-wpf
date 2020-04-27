CREATE TABLE [dbo].[PokerBetLimitSet]
(
[RowID] [bigint] NOT NULL,
[CompNo] [int] NOT NULL,
[CageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[CurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[BigBlind] [numeric] (18, 4) NOT NULL,
[SmallBlind] [numeric] (18, 4) NOT NULL,
[MinCapital] [numeric] (18, 4) NOT NULL,
[EffectDT] [datetime2] NOT NULL,
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[UpdBy] [bigint] NOT NULL,
[UpdDT] [datetime2] NOT NULL,
[CrtBy] [bigint] NOT NULL,
[CrtTimestamp] [datetime2] NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[PokerBetLimitSet] ADD CONSTRAINT [PK_PokerBetLimitSet] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

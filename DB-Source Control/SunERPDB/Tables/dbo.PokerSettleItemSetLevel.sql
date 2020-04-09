CREATE TABLE [dbo].[PokerSettleItemSetLevel]
(
[RowID] [bigint] NOT NULL,
[AgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[LvlAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[AgentLevel] [int] NOT NULL,
[Type] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[EffectYearMth] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[ExpireYearMth] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[IsShareGrp] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[ShareLevel] [int] NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[PokerSettleItemSetLevel] ADD CONSTRAINT [PokerSettleItemSetLevel_pk] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

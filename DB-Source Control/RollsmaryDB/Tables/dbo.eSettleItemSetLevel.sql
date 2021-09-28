CREATE TABLE [dbo].[eSettleItemSetLevel]
(
[RowID] [bigint] NOT NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wLvlAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAgentLevel] [int] NOT NULL,
[wType] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wEffectYearMth] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wExpireYearMth] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wIsShareGrp] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wShareLevel] [int] NULL
) ON [OLTP_DFG]
WITH
(
DATA_COMPRESSION = PAGE
)
GO
ALTER TABLE [dbo].[eSettleItemSetLevel] ADD CONSTRAINT [eSettleItemSetLevel_pk] PRIMARY KEY CLUSTERED  ([RowID]) WITH (DATA_COMPRESSION = PAGE) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [PI_eSettleItemSetLevel01] ON [dbo].[eSettleItemSetLevel] ([wAgentCodeIn], [wLvlAgentCodeIn], [wEffectYearMth]) WITH (FILLFACTOR=100, DATA_COMPRESSION = PAGE) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_eSettleItemSetLevel03] ON [dbo].[eSettleItemSetLevel] ([wEffectYearMth], [wExpireYearMth]) INCLUDE ([wAgentCodeIn], [wLvlAgentCodeIn]) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_eSettleItemSetLevel02] ON [dbo].[eSettleItemSetLevel] ([wLvlAgentCodeIn], [wAgentCodeIn], [wEffectYearMth]) WITH (FILLFACTOR=100, DATA_COMPRESSION = PAGE) ON [OLTP_IFG]
GO

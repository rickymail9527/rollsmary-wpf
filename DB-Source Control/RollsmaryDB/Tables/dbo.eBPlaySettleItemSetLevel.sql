CREATE TABLE [dbo].[eBPlaySettleItemSetLevel]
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
GO
ALTER TABLE [dbo].[eBPlaySettleItemSetLevel] ADD CONSTRAINT [eBPlaySettleItemSetLevel_pk] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

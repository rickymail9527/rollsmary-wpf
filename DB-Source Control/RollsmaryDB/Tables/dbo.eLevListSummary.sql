CREATE TABLE [dbo].[eLevListSummary]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wLvlAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wLevel] [int] NULL,
[wIsShare] [int] NULL,
[wShareLevel] [int] NULL,
[wShareLevel_Grp] [int] NULL,
[wLvlShareLevel] [int] NULL,
[wGroupHasCapital] [bit] NULL,
[wSHRGroup] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wAgentCodeIn_Grp] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wEffectYearMth] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eLevListS__wEffe__59FE5733] DEFAULT (''),
[wCrtBy] [bigint] NULL,
[wCrtDt] [datetime2] NULL,
[wUpdBy] [bigint] NULL,
[wUpdDt] [datetime2] NULL CONSTRAINT [DF__eLevListS__wUpdD__72D28FF0] DEFAULT ([dbo].[fnUTC8Now]())
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eLevListSummary] ADD CONSTRAINT [PK_eLevListSummary] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [IX_eLevListSummary_wEffectYearMth] ON [dbo].[eLevListSummary] ([wEffectYearMth]) INCLUDE ([wAgentCodeIn], [wGroupHasCapital], [wIsShare], [wLevel], [wLvlAgentCodeIn], [wLvlShareLevel], [wShareLevel], [wShareLevel_Grp], [wSHRGroup], [wType]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO

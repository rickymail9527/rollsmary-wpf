CREATE TABLE [dbo].[mAgentFollow]
(
[RowID] [bigint] NOT NULL,
[wCurDateTime] [datetime2] NOT NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wDeptRid] [bigint] NOT NULL,
[wTeamRid] [bigint] NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mAgentFollow_wStatus] DEFAULT ('T'),
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wYearMth] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mAgentFollow_wYearMth] DEFAULT (''),
[wOrgRID] [bigint] NOT NULL CONSTRAINT [DF_mAgentFollow_wOrgRid] DEFAULT ((0))
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[mAgentFollow] ADD CONSTRAINT [PK_mAgentFollow] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [PI_mAgentFollow_03] ON [dbo].[mAgentFollow] ([wAgentCodeIn], [wStatus], [wYearMth]) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_AgentFollow01] ON [dbo].[mAgentFollow] ([wDeptRid], [wTeamRid], [wStatus], [wAgentCodeIn]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [PI_AgentFollow02] ON [dbo].[mAgentFollow] ([wStatus], [wYearMth], [wOrgRID]) INCLUDE ([wAgentCodeIn], [wDeptRid], [wTeamRid]) ON [PRIMARY]
GO
EXEC sp_addextendedproperty N'MS_Description', N'Empty String = Current', 'SCHEMA', N'dbo', 'TABLE', N'mAgentFollow', 'COLUMN', N'wYearMth'
GO

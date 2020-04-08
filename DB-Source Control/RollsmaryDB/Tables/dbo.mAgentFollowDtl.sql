CREATE TABLE [dbo].[mAgentFollowDtl]
(
[RowID] [bigint] NOT NULL,
[wAgentFollowRid] [bigint] NOT NULL,
[wUsrRid] [bigint] NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mAgentFollowDtl_wStatus] DEFAULT ('T'),
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wYearMth] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mAgentFollowDtl_wYearMth] DEFAULT (''),
[wOrgRID] [bigint] NOT NULL CONSTRAINT [DF_mAgentFollowDtl_wOrgRID] DEFAULT ((0)),
[wIsMainInCharge] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mAgentFollowDtl_wIsMainInCharge] DEFAULT ('N'),
[wCurDateTime] [datetime2] NOT NULL CONSTRAINT [DF_mAgentFollowDtl_wCurDateTime] DEFAULT (''),
[wIsComm] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mAgentFollowDtl_wIsComm] DEFAULT ('N')
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[mAgentFollowDtl] ADD CONSTRAINT [PK_mAgentFollowDtl] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [PI_AgentFollowDtl01] ON [dbo].[mAgentFollowDtl] ([wStatus], [wYearMth], [wOrgRID]) INCLUDE ([wAgentFollowRid], [wIsMainInCharge], [wUsrRid]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_AgentFollowDtl02] ON [dbo].[mAgentFollowDtl] ([wStatus], [wYearMth], [wUsrRid]) INCLUDE ([wAgentFollowRid]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_AgentFollowDtl03] ON [dbo].[mAgentFollowDtl] ([wUsrRid], [wStatus]) INCLUDE ([wAgentFollowRid], [wYearMth]) ON [OLTP_IFG]
GO
EXEC sp_addextendedproperty N'MS_Description', N'Empty String = Current', 'SCHEMA', N'dbo', 'TABLE', N'mAgentFollowDtl', 'COLUMN', N'wYearMth'
GO

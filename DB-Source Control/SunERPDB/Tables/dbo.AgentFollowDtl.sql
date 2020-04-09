CREATE TABLE [dbo].[AgentFollowDtl]
(
[RowID] [bigint] NOT NULL,
[AgentFollowRid] [bigint] NOT NULL,
[UsrRid] [bigint] NOT NULL,
[OrgRID] [bigint] NOT NULL CONSTRAINT [DF__AgentFoll__OrgRI__186C9245] DEFAULT ((0)),
[IsComm] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__AgentFoll__IsCom__1960B67E] DEFAULT ('N'),
[IsMainInCharge] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__AgentFoll__IsMai__1A54DAB7] DEFAULT ('N'),
[YearMth] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__AgentFoll__YearM__1B48FEF0] DEFAULT (''),
[CurDateTime] [datetime2] NOT NULL,
[Status] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[CrtBy] [bigint] NOT NULL,
[CrtDt] [datetime2] NOT NULL,
[UpdBy] [bigint] NOT NULL,
[UpdDt] [datetime2] NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[AgentFollowDtl] ADD CONSTRAINT [PK__AgentFol__FFEE7451D9BAA307] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

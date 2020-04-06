CREATE TABLE [dbo].[AgentFollow]
(
[RowID] [bigint] NOT NULL,
[CurDateTime] [datetime2] NOT NULL,
[AgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[DeptRid] [bigint] NOT NULL,
[TeamRid] [bigint] NOT NULL,
[OrgRID] [bigint] NOT NULL CONSTRAINT [DF__AgentFoll__OrgRI__149C0161] DEFAULT ((0)),
[YearMth] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__AgentFoll__YearM__1590259A] DEFAULT (''),
[Status] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[CrtBy] [bigint] NOT NULL,
[CrtDt] [datetime2] NOT NULL,
[UpdBy] [bigint] NOT NULL,
[UpdDt] [datetime2] NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[AgentFollow] ADD CONSTRAINT [PK__AgentFol__FFEE74516EA4E7EB] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

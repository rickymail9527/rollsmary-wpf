CREATE TABLE [dbo].[AgentFollowMovementDtl]
(
[RowID] [bigint] NOT NULL,
[AgentFollowMovementRid] [bigint] NOT NULL,
[RefOrgRID] [bigint] NOT NULL,
[RefRID] [bigint] NOT NULL,
[AgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[TeamRID] [bigint] NOT NULL,
[UsrRID] [bigint] NOT NULL,
[IsMainInCharge] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[IsComm] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[RecAction] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[ActionRemark] [nvarchar] (4000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[Status] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[CrtBy] [bigint] NOT NULL,
[CrtDt] [datetime2] NOT NULL,
[UpdBy] [bigint] NOT NULL,
[UpdDt] [datetime2] NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[AgentFollowMovementDtl] ADD CONSTRAINT [PK__AgentFol__FFEE745179A4778F] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

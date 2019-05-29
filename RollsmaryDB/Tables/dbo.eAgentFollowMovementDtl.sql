CREATE TABLE [dbo].[eAgentFollowMovementDtl]
(
[RowID] [bigint] NOT NULL,
[wAgentFollowMovementRid] [bigint] NOT NULL,
[wAgentFollowDtlRid] [bigint] NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wTeamRid] [bigint] NULL,
[wUsrRid] [bigint] NULL,
[wIsMainInCharge] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wTeamRid_org] [bigint] NULL,
[wUsrRid_org] [bigint] NULL,
[wIsMainInCharge_org] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wAction] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eAgentFollowMovementDtl] ADD CONSTRAINT [PK_eAgentFollowMovementDtl] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

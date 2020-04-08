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
[wUpdBy] [bigint] NOT NULL,
[wIsCommOrg] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAgentFollowMovementDtl_wIsCommOrg] DEFAULT ('N'),
[wIsCommNew] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAgentFollowMovementDtl_wIsCommNew] DEFAULT ('N'),
[wActionCode] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAgentFollowMovementDtl_wActionCode] DEFAULT (''),
[wActionDesc] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAgentFollowMovementDtl_wActionDesc] DEFAULT (''),
[wActionRemark] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAgentFollowMovementDtl_wActionRemark] DEFAULT (''),
[wType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAgentFollowMovementDtl_wType] DEFAULT ('')
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eAgentFollowMovementDtl] ADD CONSTRAINT [PK_eAgentFollowMovementDtl] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
EXEC sp_addextendedproperty N'MS_Description', N'FOLLOW = 最新跟進, ISCOMM = 業績跟進', 'SCHEMA', N'dbo', 'TABLE', N'eAgentFollowMovementDtl', 'COLUMN', N'wType'
GO

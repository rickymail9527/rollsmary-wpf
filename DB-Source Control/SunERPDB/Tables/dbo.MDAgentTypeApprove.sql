CREATE TABLE [dbo].[MDAgentTypeApprove]
(
[RowID] [bigint] NOT NULL,
[AgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_MDAgentTypeApprove_AgentCodeIn] DEFAULT (''),
[RefNo] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_MDAgentTypeApprove_RefNo] DEFAULT (''),
[AgentType] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_MDAgentTypeApprove_AgentType] DEFAULT (''),
[RecStatus] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_MDAgentTypeApprove_RecStatus] DEFAULT (''),
[Remark] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_MDAgentTypeApprove_Remark] DEFAULT (''),
[CrtTimestamp] [datetime2] NOT NULL CONSTRAINT [DF_MDAgentTypeApprove_CrtTimestamp] DEFAULT ([dbo].[fnUTC8Now]()),
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF_MDAgentTypeApprove_UpdDT] DEFAULT ([dbo].[fnUTC8Now]()),
[UpdBy] [bigint] NOT NULL CONSTRAINT [DF_MDAgentTypeApprove_UpdBy] DEFAULT ((0)),
[CrtBy] [bigint] NOT NULL CONSTRAINT [DF_MDAgentTypeApprove_CrtBy] DEFAULT ((0)),
[ApprovedBy] [bigint] NOT NULL CONSTRAINT [DF_MDAgentTypeApprove_ApprovedBy] DEFAULT ((0))
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[MDAgentTypeApprove] ADD CONSTRAINT [PK_MDAgentTypeApprove] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

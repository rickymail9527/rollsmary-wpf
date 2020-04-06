CREATE TABLE [dbo].[AgentProfileRollingRelated]
(
[RowID] [bigint] NOT NULL,
[CrtTimestamp] [datetime2] NOT NULL CONSTRAINT [DF_AgentProfileRollingRelated_CrtTimestamp] DEFAULT ([dbo].[fnUTC8Now]()),
[AgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileRollingRelated_AgentCodeIn] DEFAULT (''),
[RelatedAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileRollingRelated_RelatedAgentCodeIn] DEFAULT (''),
[RollTypeCode] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileRollingRelated_RollTypeCode] DEFAULT (''),
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileRollingRelated_RecStatus] DEFAULT ('A'),
[UpdBy] [bigint] NOT NULL,
[UpdDT] [datetime2] NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[AgentProfileRollingRelated] ADD CONSTRAINT [PK_AgentProfileRollingRelated] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
EXEC sp_addextendedproperty N'MS_Description', N'代理', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileRollingRelated', 'COLUMN', N'AgentCodeIn'
GO
EXEC sp_addextendedproperty N'MS_Description', N'A/T', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileRollingRelated', 'COLUMN', N'RecStatus'
GO
EXEC sp_addextendedproperty N'MS_Description', N'連結戶口', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileRollingRelated', 'COLUMN', N'RelatedAgentCodeIn'
GO
EXEC sp_addextendedproperty N'MS_Description', N'月息:MI/股本:S/現金:C/IOU:I/公司IOU:CI', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileRollingRelated', 'COLUMN', N'RollTypeCode'
GO

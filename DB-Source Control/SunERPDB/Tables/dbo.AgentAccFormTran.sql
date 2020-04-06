CREATE TABLE [dbo].[AgentAccFormTran]
(
[RowID] [bigint] NOT NULL,
[CompNo] [int] NOT NULL,
[SeqNo] [int] NOT NULL,
[CrtTimestamp] [datetime2] NOT NULL CONSTRAINT [DF_AgentAccFormTran_CrtTimestamp] DEFAULT ([dbo].[fnUTC8Now]()),
[CrtBy] [bigint] NOT NULL,
[UpdBy] [bigint] NOT NULL,
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF_AgentAccFormTran_UpdDT] DEFAULT ([dbo].[fnUTC8Now]()),
[FormNumber] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentAccFormTran_FormNumber] DEFAULT (''),
[AgentType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentAccFormTran_AgentType] DEFAULT (''),
[AgentCodeOld] [nvarchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[AgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentAccFormTran_AgentCodeIn] DEFAULT (''),
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentAccFormTran_RecStatus] DEFAULT ('P'),
[AgentXML] [xml] NOT NULL,
[UsrSMSTelXML] [xml] NOT NULL,
[UsrSMSGroupSetXML] [xml] NOT NULL,
[AuthAccessXML] [xml] NULL,
[SunAppsPermissionXML] [xml] NULL,
[TermsVer] [int] NOT NULL CONSTRAINT [DF_AgentAccFormTran_TermsVer] DEFAULT ((1))
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[AgentAccFormTran] ADD CONSTRAINT [PK_AgentAccFormTran] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
EXEC sp_addextendedproperty N'MS_Description', N'AGENT / AUTH', 'SCHEMA', N'dbo', 'TABLE', N'AgentAccFormTran', 'COLUMN', N'AgentType'
GO
EXEC sp_addextendedproperty N'MS_Description', N'P - Pending
A - Active
C - Close
D - Del', 'SCHEMA', N'dbo', 'TABLE', N'AgentAccFormTran', 'COLUMN', N'RecStatus'
GO

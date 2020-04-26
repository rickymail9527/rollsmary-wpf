CREATE TABLE [dbo].[AgentAccFormTranLog]
(
[RowID] [bigint] NOT NULL,
[SeqNo] [int] NOT NULL CONSTRAINT [DF_AgentAccFormTranLog_SeqNo] DEFAULT ((0)),
[AgentType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[AgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentAccFormTranLog_AgentCodeIn] DEFAULT (''),
[FormNumber] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[TermsVer] [int] NOT NULL CONSTRAINT [DF_AgentAccFormTranLog_TermsVer] DEFAULT ((0)),
[AgentData] [xml] NOT NULL,
[AgentExtData] [xml] NULL,
[AccFormSignID] [bigint] NOT NULL,
[UsrSMSTelData] [xml] NULL,
[AuthAccessData] [xml] NULL,
[SunAppsPermissionData] [xml] NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[AgentAccFormTranLog] ADD CONSTRAINT [PK_AgentAccFormTranLog] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

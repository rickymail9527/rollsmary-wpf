CREATE TABLE [dbo].[AgentProfileCallPeriod]
(
[RowID] [bigint] NOT NULL,
[CrtTimestamp] [datetime2] NOT NULL CONSTRAINT [DF_AgentProfileCallPeriod_CrtTimestamp] DEFAULT ([dbo].[fnUTC8Now]()),
[AgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileCallPeriod_AgentCodeIn] DEFAULT (''),
[AuthAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileCallPeriod_AuthAgentCodeIn] DEFAULT (''),
[UsrSMSTelRID] [bigint] NOT NULL CONSTRAINT [DF_AgentProfileCallPeriod_UsrSMSTelRID] DEFAULT ((0)),
[WeekDayList] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileCallPeriod_WeekDayList] DEFAULT (''),
[StartTime] [time] NOT NULL CONSTRAINT [DF_AgentProfileCallPeriod_StartTime] DEFAULT ('00:00'),
[EndTime] [time] NOT NULL CONSTRAINT [DF_AgentProfileCallPeriod_EndTime] DEFAULT ('00:00'),
[TelStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileCallPeriod_TelStatus] DEFAULT ('A'),
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileCallPeriod_RecStatus] DEFAULT ('A'),
[UpdBy] [bigint] NOT NULL CONSTRAINT [DF_AgentProfileCallPeriod_UpdBy] DEFAULT ((0)),
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF_AgentProfileCallPeriod_UpdDT] DEFAULT ([dbo].[fnUTC8Now]())
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[AgentProfileCallPeriod] ADD CONSTRAINT [PK_AgentProfileCallPeriod] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

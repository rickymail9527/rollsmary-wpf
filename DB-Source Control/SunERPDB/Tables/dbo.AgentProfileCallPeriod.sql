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
EXEC sp_addextendedproperty N'MS_Description', N'代理', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileCallPeriod', 'COLUMN', N'AgentCodeIn'
GO
EXEC sp_addextendedproperty N'MS_Description', N'授權人戶口', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileCallPeriod', 'COLUMN', N'AuthAgentCodeIn'
GO
EXEC sp_addextendedproperty N'MS_Description', N'結束時間', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileCallPeriod', 'COLUMN', N'EndTime'
GO
EXEC sp_addextendedproperty N'MS_Description', N'A/T', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileCallPeriod', 'COLUMN', N'RecStatus'
GO
EXEC sp_addextendedproperty N'MS_Description', N'開始時間', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileCallPeriod', 'COLUMN', N'StartTime'
GO
EXEC sp_addextendedproperty N'MS_Description', N'電話狀態A/T, A:  ON,  T: OFF', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileCallPeriod', 'COLUMN', N'TelStatus'
GO
EXEC sp_addextendedproperty N'MS_Description', N'授權人電話UsrSMSTel.RowID/RollsMary.dbo.eUsrSMSTel.RowID', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileCallPeriod', 'COLUMN', N'UsrSMSTelRID'
GO
EXEC sp_addextendedproperty N'MS_Description', N'星期幾,0,1,2,3,4,5,6:  0星期日, 1星期一, 2星期二, ... ....', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileCallPeriod', 'COLUMN', N'WeekDayList'
GO

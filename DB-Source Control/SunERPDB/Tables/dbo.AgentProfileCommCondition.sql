CREATE TABLE [dbo].[AgentProfileCommCondition]
(
[RowID] [bigint] NOT NULL,
[CrtTimestamp] [datetime2] NOT NULL CONSTRAINT [DF_AgentProfileCommCondition_CrtTimestamp] DEFAULT ([dbo].[fnUTC8Now]()),
[AgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileCommCondition_AgentCodeIn] DEFAULT (''),
[RollTypeGroup] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileCommCondition_RollTypeGroup] DEFAULT (''),
[FromRollingAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_AgentProfileCommCondition_FromRollingAmt] DEFAULT ((0)),
[ToRollingAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_AgentProfileCommCondition_ToRollingAmt] DEFAULT ((0)),
[CommCondition] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileCommCondition_CommCondition] DEFAULT (''),
[AdjComm] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_AgentProfileCommCondition_AdjComm] DEFAULT ((0)),
[ExpiryPeriod] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileCommCondition_ExpiryPeriod] DEFAULT (''),
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileCommCondition_RecStatus] DEFAULT ('A'),
[UpdBy] [bigint] NOT NULL CONSTRAINT [DF_AgentProfileCommCondition_UpdBy] DEFAULT ((0)),
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF_AgentProfileCommCondition_UpdDT] DEFAULT ([dbo].[fnUTC8Now]())
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[AgentProfileCommCondition] ADD CONSTRAINT [PK_AgentProfileCommCondition] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

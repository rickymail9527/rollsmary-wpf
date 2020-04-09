CREATE TABLE [dbo].[AgentProfileComm]
(
[RowID] [bigint] NOT NULL,
[CompNo] [int] NOT NULL CONSTRAINT [DF_AgentProfileComm_CompNo] DEFAULT ((0)),
[CageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileComm_CageCodeIn] DEFAULT (''),
[CrtTimestamp] [datetime2] NOT NULL CONSTRAINT [DF_AgentProfileComm_CrtTimestamp] DEFAULT ([dbo].[fnUTC8Now]()),
[AgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileComm_AgentCodeIn] DEFAULT (''),
[ProfileTranType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileComm_ProfileTranType] DEFAULT (''),
[RollTypeGroup] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileComm_RollTypeGroup] DEFAULT (''),
[CommCondition] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileComm_CommCondition] DEFAULT (''),
[AdjComm] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_AgentProfileComm_AdjComm] DEFAULT ((0)),
[SharePoint] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_AgentProfileComm_SharePoint] DEFAULT ((0)),
[NoSharePoint] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_AgentProfileComm_NoSharePoint] DEFAULT ((0)),
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileComm_RecStatus] DEFAULT ('A'),
[UpdBy] [bigint] NOT NULL CONSTRAINT [DF_AgentProfileComm_UpdBy] DEFAULT ((0)),
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF_AgentProfileComm_UpdDT] DEFAULT ([dbo].[fnUTC8Now]())
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[AgentProfileComm] ADD CONSTRAINT [PK_AgentProfileComm] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

CREATE TABLE [dbo].[AgentProfileCommSetHist]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[OrigRowID] [bigint] NOT NULL,
[OrigCrtTimestamp] [datetime2] NOT NULL CONSTRAINT [DF_AgentProfileCommSetHist_OrigCrtTimestamp] DEFAULT ([dbo].[fnUTC8Now]()),
[CrtTimestamp] [datetime2] NOT NULL CONSTRAINT [DF_AgentProfileCommSetHist_CrtTimestamp] DEFAULT ([dbo].[fnUTC8Now]()),
[AgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileCommSetHist_AgentCodeIn] DEFAULT (''),
[ProfileTranType] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileCommSetHist_LvlAgentCodeIn] DEFAULT (''),
[CageYear] [varchar] (4) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileCommSetHist_CageYear] DEFAULT (''),
[CageMonth] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileCommSetHist_CageMonth] DEFAULT (''),
[BaseLevel] [int] NOT NULL CONSTRAINT [DF_AgentProfileCommSetHist_BaseLevel] DEFAULT ((0)),
[RollTypeGroup] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileCommSetHist_RollTypeGroup] DEFAULT (''),
[LocationGrp] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileCommSetHist_LocationGrp] DEFAULT (''),
[CompNo] [int] NOT NULL CONSTRAINT [DF_AgentProfileCommSetHist_CompNo] DEFAULT ((0)),
[CageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileCommSetHist_CageCodeIn] DEFAULT (''),
[CurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileCommSetHist_CurrCode] DEFAULT (''),
[UseAdvanced] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileCommSetHist_UseAdvanced] DEFAULT (''),
[CommRate] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_AgentProfileCommSetHist_CommRate] DEFAULT ((0)),
[HavePoint] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileCommSetHist_HavePoint] DEFAULT (''),
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileCommSetHist_RecStatus] DEFAULT ('A'),
[UpdDataSource] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileCommSetHist_UpdDataSource] DEFAULT (''),
[UpdDataAction] [int] NOT NULL CONSTRAINT [DF_AgentProfileCommSetHist_UpdDataAction] DEFAULT ((1)),
[UpdUUID] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileCommSetHist_UpdUUID] DEFAULT (''),
[UpdBy] [bigint] NOT NULL CONSTRAINT [DF_AgentProfileCommSetHist_UpdBy] DEFAULT ((0)),
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF_AgentProfileCommSetHist_UpdDT] DEFAULT ([dbo].[fnUTC8Now]())
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[AgentProfileCommSetHist] ADD CONSTRAINT [PK_AgentProfileCommSetHist] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

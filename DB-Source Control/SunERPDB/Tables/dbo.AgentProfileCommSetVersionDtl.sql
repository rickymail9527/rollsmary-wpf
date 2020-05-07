CREATE TABLE [dbo].[AgentProfileCommSetVersionDtl]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[CrtTimestamp] [datetime2] NOT NULL CONSTRAINT [DF_AgentProfileCommSetVersionDtl_CrtTimestamp1] DEFAULT ([dbo].[fnUTC8Now]()),
[OrgCrtTimestamp] [datetime2] NOT NULL CONSTRAINT [DF_AgentProfileCommSetVersionDtl_CrtTimestamp] DEFAULT ([dbo].[fnUTC8Now]()),
[AgentProfileCommSetVersionRID] [bigint] NOT NULL CONSTRAINT [DF_AgentProfileCommSetVersionDtl_AgentProfileCommSetVersionRID] DEFAULT ((0)),
[AgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileCommSetVersionDtl_AgentCodeIn] DEFAULT (''),
[ProfileTranType] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileCommSetVersionDtl_ProfileTranType] DEFAULT (''),
[CageYear] [varchar] (4) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileCommSetVersionDtl_CageYear] DEFAULT (''),
[CageMonth] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileCommSetVersionDtl_CageMonth] DEFAULT (''),
[BaseLevel] [int] NOT NULL CONSTRAINT [DF_AgentProfileCommSetVersionDtl_BaseLevel] DEFAULT ((0)),
[RollTypeGroup] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileCommSetVersionDtl_RollTypeGroup] DEFAULT (''),
[LocationGrp] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileCommSetVersionDtl_LocationGrp] DEFAULT (''),
[CompNo] [int] NOT NULL CONSTRAINT [DF_AgentProfileCommSetVersionDtl_CompNo] DEFAULT ((0)),
[CageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileCommSetVersionDtl_CageCodeIn] DEFAULT (''),
[CurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileCommSetVersionDtl_CurrCode] DEFAULT (''),
[UseAdvanced] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileCommSetVersionDtl_UseAdvanced] DEFAULT (''),
[CommRate] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_AgentProfileCommSetVersionDtl_CommRate] DEFAULT ((0)),
[HavePoint] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileCommSetVersionDtl_HavePoint] DEFAULT (''),
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileCommSetVersionDtl_RecStatus] DEFAULT ('A'),
[RecKey] [varchar] (36) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileCommSetVersionDtl_RecKey] DEFAULT (''),
[UpdDataSource] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileCommSetVersionDtl_UpdDataSource] DEFAULT (''),
[UpdDataAction] [int] NOT NULL CONSTRAINT [DF_AgentProfileCommSetVersionDtl_UpdDataAction] DEFAULT ((1)),
[OrgUpdUUID] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileCommSetVersionDtl_UpdUUID1] DEFAULT (''),
[UpdUUID] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileCommSetVersionDtl_UpdUUID] DEFAULT (''),
[UpdBy] [bigint] NOT NULL CONSTRAINT [DF_AgentProfileCommSetVersionDtl_UpdBy] DEFAULT ((0)),
[OrgUpdDT] [datetime2] NOT NULL CONSTRAINT [DF_AgentProfileCommSetVersionDtl_UpdDT1] DEFAULT ([dbo].[fnUTC8Now]()),
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF_AgentProfileCommSetVersionDtl_UpdDT] DEFAULT ([dbo].[fnUTC8Now]())
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[AgentProfileCommSetVersionDtl] ADD CONSTRAINT [PK_AgentProfileCommSetVersionDtl] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

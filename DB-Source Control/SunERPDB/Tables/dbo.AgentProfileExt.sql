CREATE TABLE [dbo].[AgentProfileExt]
(
[RowID] [bigint] NOT NULL,
[CrtTimestamp] [datetime2] NOT NULL CONSTRAINT [DF_AgentProfileExt_CrtTimestamp] DEFAULT ([dbo].[fnUTC8Now]()),
[AgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileExt_AgentCodeIn] DEFAULT (''),
[PointExpiryPeriod] [int] NOT NULL CONSTRAINT [DF_AgentProfileExt_PointExpiryPeriod] DEFAULT ((0)),
[PointDiscount] [decimal] (18, 4) NOT NULL CONSTRAINT [DF_AgentProfileExt_PointDiscount] DEFAULT ((0)),
[InstHavePoint] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileExt_InstHavePoint] DEFAULT (''),
[InstIncludeShareArchive] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileExt_InstIncludeShareArchive] DEFAULT (''),
[InstMthCommLocationGrp] [varchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileExt_InstMthCommLocationGrp] DEFAULT (''),
[CanBPlayMaxRatio] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileExt_CanBPlayMaxRatio] DEFAULT (''),
[IsBPlaySecretPlay] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileExt_IsBPlaySecretPlay] DEFAULT (''),
[BPlayMaxLimitMultiple] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_AgentProfileExt_BPlayMaxLimitMultiple] DEFAULT ((0)),
[CreditDay] [int] NOT NULL CONSTRAINT [DF_AgentProfileExt_CreditDay] DEFAULT ((0)),
[PenaltyRate] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_AgentProfileExt_PenaltyRate] DEFAULT ((0)),
[EnableAppsSetting] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileExt_EnableAppsSetting] DEFAULT (''),
[NotifyBeforeDueDate] [int] NOT NULL CONSTRAINT [DF_AgentProfileExt_NotifyBeforeDueDate] DEFAULT ((0)),
[EnableOverdueApproval] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileExt_EnableOverdueApproval] DEFAULT (''),
[ConditionOverdueDay] [int] NOT NULL CONSTRAINT [DF_AgentProfileExt_ConditionOverdueDay] DEFAULT ((0)),
[ConditionOverAmout] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_AgentProfileExt_ConditionOverAmout] DEFAULT ((0)),
[ApproveRolling] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileExt_ApproveRolling] DEFAULT (''),
[ApproveWithdrawal] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileExt_ApproveWithdrawal] DEFAULT (''),
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileExt_RecStatus] DEFAULT ((0)),
[UpdBy] [bigint] NOT NULL CONSTRAINT [DF_AgentProfileExt_UpdBy] DEFAULT ((0)),
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF_AgentProfileExt_UpdDT] DEFAULT ([dbo].[fnUTC8Now]())
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[AgentProfileExt] ADD CONSTRAINT [PK_AgentProfileExt] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

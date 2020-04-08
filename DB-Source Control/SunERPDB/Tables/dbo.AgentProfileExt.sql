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
EXEC sp_addextendedproperty N'MS_Description', N'代理 ', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileExt', 'COLUMN', N'AgentCodeIn'
GO
EXEC sp_addextendedproperty N'MS_Description', N'出碼開工批示', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileExt', 'COLUMN', N'ApproveRolling'
GO
EXEC sp_addextendedproperty N'MS_Description', N'取款/轉賬批示', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileExt', 'COLUMN', N'ApproveWithdrawal'
GO
EXEC sp_addextendedproperty N'MS_Description', N'最高封頂倍數', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileExt', 'COLUMN', N'BPlayMaxLimitMultiple'
GO
EXEC sp_addextendedproperty N'MS_Description', N'最高佔成', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileExt', 'COLUMN', N'CanBPlayMaxRatio'
GO
EXEC sp_addextendedproperty N'MS_Description', N'貸款金額多於', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileExt', 'COLUMN', N'ConditionOverAmout'
GO
EXEC sp_addextendedproperty N'MS_Description', N'貸款過期天數多於', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileExt', 'COLUMN', N'ConditionOverdueDay'
GO
EXEC sp_addextendedproperty N'MS_Description', N'簽碼免息天期', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileExt', 'COLUMN', N'CreditDay'
GO
EXEC sp_addextendedproperty N'MS_Description', N'開通戶口APPS個人化設定Y/N', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileExt', 'COLUMN', N'EnableAppsSetting'
GO
EXEC sp_addextendedproperty N'MS_Description', N'下線過期貸款批示Y/N', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileExt', 'COLUMN', N'EnableOverdueApproval'
GO
EXEC sp_addextendedproperty N'MS_Description', N'即出有積分Y/N', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileExt', 'COLUMN', N'InstHavePoint'
GO
EXEC sp_addextendedproperty N'MS_Description', N'即出包含股東業績Y/N', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileExt', 'COLUMN', N'InstIncludeShareArchive'
GO
EXEC sp_addextendedproperty N'MS_Description', N'即出月結佣地區.以'',''號分開.e.g.mac01,philip02', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileExt', 'COLUMN', N'InstMthCommLocationGrp'
GO
EXEC sp_addextendedproperty N'MS_Description', N'長期偷食下線', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileExt', 'COLUMN', N'IsBPlaySecretPlay'
GO
EXEC sp_addextendedproperty N'MS_Description', N'貸款到期前通知(天)', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileExt', 'COLUMN', N'NotifyBeforeDueDate'
GO
EXEC sp_addextendedproperty N'MS_Description', N'過期利息', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileExt', 'COLUMN', N'PenaltyRate'
GO
EXEC sp_addextendedproperty N'MS_Description', N'積分折現', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileExt', 'COLUMN', N'PointDiscount'
GO
EXEC sp_addextendedproperty N'MS_Description', N'積分周期', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileExt', 'COLUMN', N'PointExpiryPeriod'
GO
EXEC sp_addextendedproperty N'MS_Description', N'A/T', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileExt', 'COLUMN', N'RecStatus'
GO
EXEC sp_addextendedproperty N'MS_Description', N' AgentProfileOthers: App相關設定(包含預備和下線個人)', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileExt', 'COLUMN', N'RowID'
GO

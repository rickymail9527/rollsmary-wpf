CREATE TABLE [dbo].[AgentAccTypeLog]
(
[AgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentAccTypeLog_AgentCodeIn] DEFAULT (''),
[UpdDataAction] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentAccTypeLog_UpdDataAction] DEFAULT (''),
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF_AgentAccTypeLog_UpdDT] DEFAULT ([dbo].[fnUTC8Now]()),
[HasUpdate] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentAccTypeLog_HasUpdate] DEFAULT ('N'),
[UpdateHasError] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentAccTypeLog_UpdateHasError] DEFAULT ('N'),
[RollingMaxDate] [datetime2] NULL,
[SysRemark] [nvarchar] (3000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentAccTypeLog_SysRemark] DEFAULT (''),
[Remark] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentAccTypeLog_Remark] DEFAULT (''),
[UpdateErrorRemark] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentAccTypeLog_UpdateErrorRemark] DEFAULT (''),
[PDate] [date] NOT NULL CONSTRAINT [DF_AgentAccTypeLog_PDate] DEFAULT ([dbo].[fnUTC8Now]()),
[CrtTimestamp] [datetime2] NOT NULL CONSTRAINT [DF_AgentAccTypeLog_CrtTimestamp] DEFAULT ([dbo].[fnUTC8Now]()),
[RuleGroupFm] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentAccTypeLog_RuleGroupFm] DEFAULT (''),
[AccountTypeFm] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentAccTypeLog_AccountTypeFm] DEFAULT (''),
[MemberDateFm] [datetime2] NULL,
[LevelDateFm] [datetime2] NULL,
[RuleGroupTo] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[AccountTypeTo] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[MemberDateTo] [datetime2] NULL,
[LevelDateTo] [datetime2] NULL,
[AccountTypeCal] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentAccTypeLog_AccountTypeCal] DEFAULT (''),
[MemberDateCal] [datetime2] NULL,
[LevelDateCal] [datetime2] NULL,
[SnapshotAccountTypeFm] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentAccTypeLog_SnapshotAccountTypeFm] DEFAULT (''),
[SnapshotAccountTypeTo] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentAccTypeLog_SnapshotAccountTypeTo] DEFAULT (''),
[LastTranV2Rid] [bigint] NOT NULL CONSTRAINT [DF_AgentAccTypeLog_LastTranV2Rid] DEFAULT ((0)),
[UsedRollingStartDt] [datetime2] NULL,
[UsedRollingEndDt] [datetime2] NULL,
[IsFmManualChangeAcctType] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentAccTypeLog_IsFmManualChangeAcctType] DEFAULT ('N'),
[IsFmManualChangeData] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentAccTypeLog_IsFmManualChangeData] DEFAULT ('N'),
[IsFmManualRecal] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentAccTypeLog_IsFmManualRecal] DEFAULT ('N'),
[IsFmChangeRuleGroup] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentAccTypeLog_IsFmChangeRuleGroup] DEFAULT ('N'),
[IsFmFirstCal] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentAccTypeLog_IsFmFirstCal] DEFAULT ('N'),
[IsFmExpired] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentAccTypeLog_IsFmExpired] DEFAULT ('N'),
[RsIsUp] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentAccTypeLog_RsIsUp] DEFAULT ('N'),
[RsIsDown] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentAccTypeLog_RsIsDown] DEFAULT ('N'),
[RsIsUpdAccTypeLevel] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentAccTypeLog_RsIsUpdAccTypeLevel] DEFAULT ('N'),
[RsIsExtendMemberDt] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentAccTypeLog_RsIsExtendMemberDt] DEFAULT ('N'),
[RsIsExtendLevelDt] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentAccTypeLog_RsIsExtendLevelDt] DEFAULT ('N'),
[RsIsUpdUsedRollingDt] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentAccTypeLog_RsIsUpdUsedRollingDt] DEFAULT ('N'),
[RsIsThisMonthNearlyDown] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentAccTypeLog_RsIsThisMonthNearlyDown] DEFAULT ('N'),
[RuleCheckType] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentAccTypeLog_RuleCheckType] DEFAULT (''),
[RuleYearMth] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentAccTypeLog_RuleYearMth] DEFAULT (''),
[RollingAmtHKD_Month] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_AgentAccTypeLog_RollingAmtHKD_Month] DEFAULT ((0)),
[RollingAmtHKD_Month_ExcludeUsed] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_AgentAccTypeLog_RollingAmtHKD_Month_ExcludeUsed] DEFAULT ((0)),
[RollingAmtHKD_OneGame] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_AgentAccTypeLog_RollingAmtHKD_OneGame] DEFAULT ((0)),
[OneGameRolling_RollTranNo] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentAccTypeLog_OneGameRolling_RollTranNo] DEFAULT (''),
[LevelUsedLastRollTranNo] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentAccTypeLog_LevelUsedLastRollTranNo] DEFAULT (''),
[RollingDay] [int] NOT NULL CONSTRAINT [DF_AgentAccTypeLog_RollingDay] DEFAULT ((0)),
[IOUOverDay] [int] NOT NULL CONSTRAINT [DF_AgentAccTypeLog_IOUOverDay] DEFAULT ((0)),
[RecKey] [varchar] (36) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentAccTypeLog_RecKey] DEFAULT (''),
[BatchNo] [int] NOT NULL CONSTRAINT [DF_AgentAccTypeLog_BatchNo] DEFAULT ((0)),
[UpdDataSource] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentAccTypeLog_UpdDataSource] DEFAULT (''),
[UpdDataTableName] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentAccTypeLog_UpdDataTableName] DEFAULT (''),
[UpdDataTableRid] [bigint] NOT NULL CONSTRAINT [DF_AgentAccTypeLog_UpdDataTableRid] DEFAULT ((0)),
[UpdBy] [bigint] NOT NULL CONSTRAINT [DF_AgentAccTypeLog_UpdBy] DEFAULT ((0)),
[CalUpKeepJson] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentAccTypeLog_CalUpKeepJson] DEFAULT ('')
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[AgentAccTypeLog] ADD CONSTRAINT [PK_AgentAccTypeLog] PRIMARY KEY CLUSTERED  ([AgentCodeIn], [UpdDataAction]) ON [OLTP_DFG]
GO
EXEC sp_addextendedproperty N'MS_Description', N'OP#34846', 'SCHEMA', N'dbo', 'TABLE', N'AgentAccTypeLog', 'COLUMN', N'AgentCodeIn'
GO
EXEC sp_addextendedproperty N'MS_Description', N'OP#35026 ', 'SCHEMA', N'dbo', 'TABLE', N'AgentAccTypeLog', 'COLUMN', N'CalUpKeepJson'
GO
EXEC sp_addextendedproperty N'MS_Description', N'更新有錯誤時的備註', 'SCHEMA', N'dbo', 'TABLE', N'AgentAccTypeLog', 'COLUMN', N'UpdateErrorRemark'
GO
EXEC sp_addextendedproperty N'MS_Description', N'Y/N有更新錯誤.e.g mAgent &  AgentAccType類型不一致', 'SCHEMA', N'dbo', 'TABLE', N'AgentAccTypeLog', 'COLUMN', N'UpdateHasError'
GO

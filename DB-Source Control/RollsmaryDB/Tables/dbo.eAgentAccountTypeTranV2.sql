CREATE TABLE [dbo].[eAgentAccountTypeTranV2]
(
[RowID] [bigint] NOT NULL,
[wBatchNo] [int] NOT NULL,
[wDate] [date] NOT NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAccountTypeFm] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAccountTypeTo] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wValidDate] [date] NOT NULL,
[wNewStarCount] [int] NOT NULL CONSTRAINT [DF_eAgentAccountTypeTranV2_wNewStarCount] DEFAULT ((0)),
[wPopStarCount] [int] NOT NULL CONSTRAINT [DF_eAgentAccountTypeTranV2_wPopStarCount] DEFAULT ((0)),
[wStarCount] [int] NOT NULL CONSTRAINT [DF_eAgentAccountTypeTranV2_wStarCount] DEFAULT ((0)),
[wKingCount] [int] NOT NULL CONSTRAINT [DF_eAgentAccountTypeTranV2_wKingCount] DEFAULT ((0)),
[wRollingAmt] [numeric] (22, 4) NOT NULL CONSTRAINT [DF_eAgentAccountTypeTranV2_wRollingAmt] DEFAULT ((0)),
[wIsManual] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAgentAccountTypeTranV2_wIsManual] DEFAULT ('N'),
[wRemark] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAgentAccountTypeTranV2_wRemark] DEFAULT (N''),
[wMemberDate] [datetime2] NULL,
[wLevelDate] [datetime2] NULL,
[wAgentLabelElite] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wPrePopStarCount] [int] NOT NULL CONSTRAINT [DF__eAgentAcc__wPreP__2492A3D2] DEFAULT ((0)),
[wPreStarCount] [int] NOT NULL CONSTRAINT [DF__eAgentAcc__wPreS__2586C80B] DEFAULT ((0)),
[wRecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAgentAccountTypeTranV2_wRecStatus] DEFAULT ('A'),
[wLastTranV2Rid] [bigint] NULL CONSTRAINT [DF_eAgentAccountTypeTranV2_wLastTranV2Rid] DEFAULT ((0)),
[wIsFmChangeRuleGroup] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAgentAccountTypeTranV2_wIsFromChangeRuleGroup] DEFAULT (''),
[wIsFmManualChangeAcctType] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAgentAccountTypeTranV2_wIsManualChangeAcctType] DEFAULT ('N'),
[wIsFmManualChangeData] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAgentAccountTypeTranV2_wIsFmManualChangeData] DEFAULT ('N'),
[wIsFmManualRecal] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAgentAccountTypeTranV2_wIsFromManualRecal] DEFAULT (''),
[wRollingMaxDate] [datetime2] NULL,
[wUsedRollingStartDt] [datetime2] NULL,
[wUsedRollingEndDt] [datetime2] NULL,
[wRuleGroupFm] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eAgentAcc__wRule__1972C985] DEFAULT (''),
[wRuleGroupTo] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAgentAccountTypeTranV2_wRuleGroup] DEFAULT (''),
[wRuleCheckType] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAgentAccountTypeTranV2_wRuleCheckType] DEFAULT (''),
[wRollingAmtHKD_Month] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eAgentAccountTypeTranV2_wRollingAmtHKD_Month] DEFAULT ((0)),
[wRollingAmtHKD_Month_ExcludeUsed] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eAgentAccountTypeTranV2_wRollingAmtHKD_Month_Up] DEFAULT ((0)),
[wRollingAmtHKD_OneGame] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eAgentAccountTypeTranV2_wRollingAmtHKD_OneGame] DEFAULT ((0)),
[wOneGameRolling_RollTranNo] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAgentAccountTypeTranV2_wOneGameRolling_RollTranNo] DEFAULT (''),
[wRollingDay] [int] NOT NULL CONSTRAINT [DF_eAgentAccountTypeTranV2_wRollingDay] DEFAULT ((0)),
[wIOUOverDay] [int] NOT NULL CONSTRAINT [DF_eAgentAccountTypeTranV2_wIOUOverDay] DEFAULT ((0)),
[wSysRemark] [nvarchar] (1500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAgentAccountTypeTranV2_wSysRemark] DEFAULT (''),
[wRecKey] [varchar] (36) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAgentAccountTypeTranV2_wRecKey] DEFAULT (''),
[wUpdDataSource] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAgentAccountTypeTranV2_wUpdDataSource] DEFAULT (''),
[wUpdDataAction] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAgentAccountTypeTranV2_wUpdDataAction] DEFAULT (''),
[wUpdDataTableName] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAgentAccountTypeTranV2_wUpdDataTableName] DEFAULT (''),
[wUpdDataTableRid] [bigint] NOT NULL CONSTRAINT [DF_eAgentAccountTypeTranV2_wUpdDataTableRid] DEFAULT ((0)),
[wIsFmFirstCal] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAgentAccountTypeTranV2_wIsFromFirstCal] DEFAULT (''),
[wIsFmExpired] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAgentAccountTypeTranV2_wIsFromExpired] DEFAULT (''),
[wRsIsUp] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAgentAccountTypeTranV2_wIsLevelUp] DEFAULT (''),
[wRsIsDown] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAgentAccountTypeTranV2_wResultIsDown] DEFAULT (''),
[wRsIsUpdAccTypeLevel] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAgentAccountTypeTranV2_wResultIsUpdAccTypeLevel] DEFAULT (''),
[wRsIsExtendMemberDt] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAgentAccountTypeTranV2_wResultIsExtendMemberDt] DEFAULT (''),
[wRsIsExtendLevelDt] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAgentAccountTypeTranV2_wIsUpdAccTypeMemberDt] DEFAULT (''),
[wRsIsUpdUsedRollingDt] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAgentAccountTypeTranV2_wIsUpdAccTypeLevel] DEFAULT (''),
[wRsIsThisMonthNearlyDown] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAgentAccountTypeTranV2_wResultIsThisMonthNearlyDown] DEFAULT (''),
[wSnapshotAccountTypeFm] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAgentAccountTypeTranV2_wSnapshotAccountTypeFm] DEFAULT (''),
[wSnapshotAccountTypeTo] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAgentAccountTypeTranV2_wSnapshotAccountTypeTo] DEFAULT (''),
[wRuleYearMth] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAgentAccountTypeTranV2_wRuleYearMth] DEFAULT (''),
[wLevelUsedLastRollTranNo] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAgentAccountTypeTranV2_wLevelUsedLastRollTranNo] DEFAULT (''),
[wMemberDateOrg] [datetime2] NULL,
[wLevelDateOrg] [datetime2] NULL,
[wUpdCompNo] [int] NOT NULL CONSTRAINT [DF_eAgentAccountTypeTranV2_wUpdCompNo] DEFAULT ((0)),
[wUpdCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAgentAccountTypeTranV2_wUpdCageCodeIn] DEFAULT ('')
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eAgentAccountTypeTranV2] ADD CONSTRAINT [PK_eAgentAccountTypeTranV2] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [idxNC01_eAgentAccountTypeTranV2_wDate] ON [dbo].[eAgentAccountTypeTranV2] ([wDate], [wAgentCodeIn]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
EXEC sp_addextendedproperty N'MS_Description', N'用於會籍變時有尊華會時才記錄,e.g. 由尊華會-->尊盈會,  或尊盈會-->尊華會時, 記錄當時的類別有什麼.', 'SCHEMA', N'dbo', 'TABLE', N'eAgentAccountTypeTranV2', 'COLUMN', N'wAgentLabelElite'
GO
EXEC sp_addextendedproperty N'MS_Description', N'股東欠M不超過60天 S2', 'SCHEMA', N'dbo', 'TABLE', N'eAgentAccountTypeTranV2', 'COLUMN', N'wIOUOverDay'
GO
EXEC sp_addextendedproperty N'MS_Description', N'Y/N  更改身份', 'SCHEMA', N'dbo', 'TABLE', N'eAgentAccountTypeTranV2', 'COLUMN', N'wIsFmChangeRuleGroup'
GO
EXEC sp_addextendedproperty N'MS_Description', N'來自Y/N  會籍到期', 'SCHEMA', N'dbo', 'TABLE', N'eAgentAccountTypeTranV2', 'COLUMN', N'wIsFmExpired'
GO
EXEC sp_addextendedproperty N'MS_Description', N'Y/N 第一條記錄', 'SCHEMA', N'dbo', 'TABLE', N'eAgentAccountTypeTranV2', 'COLUMN', N'wIsFmFirstCal'
GO
EXEC sp_addextendedproperty N'MS_Description', N'Y/N是否 手動編輯會籍', 'SCHEMA', N'dbo', 'TABLE', N'eAgentAccountTypeTranV2', 'COLUMN', N'wIsFmManualChangeAcctType'
GO
EXEC sp_addextendedproperty N'MS_Description', N'Y/N是否 手動更新數據. e.g. Fix數據, 或特別延長層級日期', 'SCHEMA', N'dbo', 'TABLE', N'eAgentAccountTypeTranV2', 'COLUMN', N'wIsFmManualChangeData'
GO
EXEC sp_addextendedproperty N'MS_Description', N'Y/N  手動計算會籍', 'SCHEMA', N'dbo', 'TABLE', N'eAgentAccountTypeTranV2', 'COLUMN', N'wIsFmManualRecal'
GO
EXEC sp_addextendedproperty N'MS_Description', N'是否手動', 'SCHEMA', N'dbo', 'TABLE', N'eAgentAccountTypeTranV2', 'COLUMN', N'wIsManual'
GO
EXEC sp_addextendedproperty N'MS_Description', N'eAgentAccountTypeTranV2.RowID 上次最後更新的記錄', 'SCHEMA', N'dbo', 'TABLE', N'eAgentAccountTypeTranV2', 'COLUMN', N'wLastTranV2Rid'
GO
EXEC sp_addextendedproperty N'MS_Description', N'層級用到最新的轉碼RollTranNo', 'SCHEMA', N'dbo', 'TABLE', N'eAgentAccountTypeTranV2', 'COLUMN', N'wLevelUsedLastRollTranNo'
GO
EXEC sp_addextendedproperty N'MS_Description', N'新星  中果條rule既count', 'SCHEMA', N'dbo', 'TABLE', N'eAgentAccountTypeTranV2', 'COLUMN', N'wNewStarCount'
GO
EXEC sp_addextendedproperty N'MS_Description', N'單場轉碼的RollTranNo', 'SCHEMA', N'dbo', 'TABLE', N'eAgentAccountTypeTranV2', 'COLUMN', N'wOneGameRolling_RollTranNo'
GO
EXEC sp_addextendedproperty N'MS_Description', N'明星  中果條rule既count', 'SCHEMA', N'dbo', 'TABLE', N'eAgentAccountTypeTranV2', 'COLUMN', N'wPopStarCount'
GO
EXEC sp_addextendedproperty N'MS_Description', N'準明星  中果條rule既count', 'SCHEMA', N'dbo', 'TABLE', N'eAgentAccountTypeTranV2', 'COLUMN', N'wPrePopStarCount'
GO
EXEC sp_addextendedproperty N'MS_Description', N'準星級  中果條rule既count', 'SCHEMA', N'dbo', 'TABLE', N'eAgentAccountTypeTranV2', 'COLUMN', N'wPreStarCount'
GO
EXEC sp_addextendedproperty N'MS_Description', N'用於關聯找回RowID, e.g.用於AgentAccType或Log OP#34846', 'SCHEMA', N'dbo', 'TABLE', N'eAgentAccountTypeTranV2', 'COLUMN', N'wRecKey'
GO
EXEC sp_addextendedproperty N'MS_Description', N'A/T 只睇A的, T停用', 'SCHEMA', N'dbo', 'TABLE', N'eAgentAccountTypeTranV2', 'COLUMN', N'wRecStatus'
GO
EXEC sp_addextendedproperty N'MS_Description', N'月轉碼(沒有排除,用於計算升級)', 'SCHEMA', N'dbo', 'TABLE', N'eAgentAccountTypeTranV2', 'COLUMN', N'wRollingAmtHKD_Month'
GO
EXEC sp_addextendedproperty N'MS_Description', N'月轉碼(排除上次用的, 可用於計算保持身份)', 'SCHEMA', N'dbo', 'TABLE', N'eAgentAccountTypeTranV2', 'COLUMN', N'wRollingAmtHKD_Month_ExcludeUsed'
GO
EXEC sp_addextendedproperty N'MS_Description', N'單場轉碼(如果中的規則是單場, 則會記錄 )', 'SCHEMA', N'dbo', 'TABLE', N'eAgentAccountTypeTranV2', 'COLUMN', N'wRollingAmtHKD_OneGame'
GO
EXEC sp_addextendedproperty N'MS_Description', N'"尊盈(代理) 本戶
當月轉碼天數
10天會達到A02"', 'SCHEMA', N'dbo', 'TABLE', N'eAgentAccountTypeTranV2', 'COLUMN', N'wRollingDay'
GO
EXEC sp_addextendedproperty N'MS_Description', N'是否降級', 'SCHEMA', N'dbo', 'TABLE', N'eAgentAccountTypeTranV2', 'COLUMN', N'wRsIsDown'
GO
EXEC sp_addextendedproperty N'MS_Description', N'延長了 LevelDate的DateTime', 'SCHEMA', N'dbo', 'TABLE', N'eAgentAccountTypeTranV2', 'COLUMN', N'wRsIsExtendLevelDt'
GO
EXEC sp_addextendedproperty N'MS_Description', N'是否延長MemberDate的DateTime', 'SCHEMA', N'dbo', 'TABLE', N'eAgentAccountTypeTranV2', 'COLUMN', N'wRsIsExtendMemberDt'
GO
EXEC sp_addextendedproperty N'MS_Description', N'即將降級', 'SCHEMA', N'dbo', 'TABLE', N'eAgentAccountTypeTranV2', 'COLUMN', N'wRsIsThisMonthNearlyDown'
GO
EXEC sp_addextendedproperty N'MS_Description', N'是否升級層級', 'SCHEMA', N'dbo', 'TABLE', N'eAgentAccountTypeTranV2', 'COLUMN', N'wRsIsUp'
GO
EXEC sp_addextendedproperty N'MS_Description', N'是否更新AccountType或LevelDate的DateTime', 'SCHEMA', N'dbo', 'TABLE', N'eAgentAccountTypeTranV2', 'COLUMN', N'wRsIsUpdAccTypeLevel'
GO
EXEC sp_addextendedproperty N'MS_Description', N'結果是否更新UserRollingDt', 'SCHEMA', N'dbo', 'TABLE', N'eAgentAccountTypeTranV2', 'COLUMN', N'wRsIsUpdUsedRollingDt'
GO
EXEC sp_addextendedproperty N'MS_Description', N'"中的規則.
e.g.單場或月轉碼"', 'SCHEMA', N'dbo', 'TABLE', N'eAgentAccountTypeTranV2', 'COLUMN', N'wRuleCheckType'
GO
EXEC sp_addextendedproperty N'MS_Description', N'"GAMBLER玩家
AGENT 代理
SHARE 股東
OTHER 外線"
', 'SCHEMA', N'dbo', 'TABLE', N'eAgentAccountTypeTranV2', 'COLUMN', N'wRuleGroupTo'
GO
EXEC sp_addextendedproperty N'MS_Description', N'中Rule的月份', 'SCHEMA', N'dbo', 'TABLE', N'eAgentAccountTypeTranV2', 'COLUMN', N'wRuleYearMth'
GO
EXEC sp_addextendedproperty N'MS_Description', N'Snapshot AccountType from', 'SCHEMA', N'dbo', 'TABLE', N'eAgentAccountTypeTranV2', 'COLUMN', N'wSnapshotAccountTypeFm'
GO
EXEC sp_addextendedproperty N'MS_Description', N'Snapshot AccountType To', 'SCHEMA', N'dbo', 'TABLE', N'eAgentAccountTypeTranV2', 'COLUMN', N'wSnapshotAccountTypeTo'
GO
EXEC sp_addextendedproperty N'MS_Description', N'E - 延期 / D 降級 / U 升級 / [ - ] 轉層', 'SCHEMA', N'dbo', 'TABLE', N'eAgentAccountTypeTranV2', 'COLUMN', N'wStatus'
GO
EXEC sp_addextendedproperty N'MS_Description', N'系統備註, .g.  Fix Data時可以標記', 'SCHEMA', N'dbo', 'TABLE', N'eAgentAccountTypeTranV2', 'COLUMN', N'wSysRemark'
GO
EXEC sp_addextendedproperty N'MS_Description', N'OP#35598 升級場館', 'SCHEMA', N'dbo', 'TABLE', N'eAgentAccountTypeTranV2', 'COLUMN', N'wUpdCageCodeIn'
GO
EXEC sp_addextendedproperty N'MS_Description', N'OP#35598 升級場館', 'SCHEMA', N'dbo', 'TABLE', N'eAgentAccountTypeTranV2', 'COLUMN', N'wUpdCompNo'
GO
EXEC sp_addextendedproperty N'MS_Description', N'更新方法', 'SCHEMA', N'dbo', 'TABLE', N'eAgentAccountTypeTranV2', 'COLUMN', N'wUpdDataAction'
GO
EXEC sp_addextendedproperty N'MS_Description', N'更新來源', 'SCHEMA', N'dbo', 'TABLE', N'eAgentAccountTypeTranV2', 'COLUMN', N'wUpdDataSource'
GO
EXEC sp_addextendedproperty N'MS_Description', N'更新的Table', 'SCHEMA', N'dbo', 'TABLE', N'eAgentAccountTypeTranV2', 'COLUMN', N'wUpdDataTableName'
GO
EXEC sp_addextendedproperty N'MS_Description', N'更新的TableRid', 'SCHEMA', N'dbo', 'TABLE', N'eAgentAccountTypeTranV2', 'COLUMN', N'wUpdDataTableRid'
GO
EXEC sp_addextendedproperty N'MS_Description', N'"升級用到的轉碼
(結束時間) <=
"', 'SCHEMA', N'dbo', 'TABLE', N'eAgentAccountTypeTranV2', 'COLUMN', N'wUsedRollingEndDt'
GO
EXEC sp_addextendedproperty N'MS_Description', N'"升級用到的轉碼
(開始時間)>"', 'SCHEMA', N'dbo', 'TABLE', N'eAgentAccountTypeTranV2', 'COLUMN', N'wUsedRollingStartDt'
GO
EXEC sp_addextendedproperty N'MS_Description', N'已經不用--舊版用於低層級保留期, 到期就睇佢要唔要降級', 'SCHEMA', N'dbo', 'TABLE', N'eAgentAccountTypeTranV2', 'COLUMN', N'wValidDate'
GO

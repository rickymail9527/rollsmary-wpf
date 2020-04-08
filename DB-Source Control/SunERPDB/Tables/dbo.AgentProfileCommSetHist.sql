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
EXEC sp_addextendedproperty N'MS_Description', N'代理 ', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileCommSetHist', 'COLUMN', N'AgentCodeIn'
GO
EXEC sp_addextendedproperty N'MS_Description', N'BaseLevel:優先級, 1基本, 2地區, 3公司, 4貨幣', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileCommSetHist', 'COLUMN', N'BaseLevel'
GO
EXEC sp_addextendedproperty N'MS_Description', N'BaseLevel=1基本/2地區時, CageCodeIn=''''', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileCommSetHist', 'COLUMN', N'CageCodeIn'
GO
EXEC sp_addextendedproperty N'MS_Description', N'月份(賬房)', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileCommSetHist', 'COLUMN', N'CageMonth'
GO
EXEC sp_addextendedproperty N'MS_Description', N'年份(賬房)', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileCommSetHist', 'COLUMN', N'CageYear'
GO
EXEC sp_addextendedproperty N'MS_Description', N'佣金(每10萬)', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileCommSetHist', 'COLUMN', N'CommRate'
GO
EXEC sp_addextendedproperty N'MS_Description', N'BaseLevel=1基本/2地區時, CompNo=0', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileCommSetHist', 'COLUMN', N'CompNo'
GO
EXEC sp_addextendedproperty N'MS_Description', N'貨幣,只有BaseLevel=4貨幣時,CurrCode 才有值', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileCommSetHist', 'COLUMN', N'CurrCode'
GO
EXEC sp_addextendedproperty N'MS_Description', N'是否有積分Y/N', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileCommSetHist', 'COLUMN', N'HavePoint'
GO
EXEC sp_addextendedproperty N'MS_Description', N'地區', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileCommSetHist', 'COLUMN', N'LocationGrp'
GO
EXEC sp_addextendedproperty N'MS_Description', N'I 自己/D下線預設', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileCommSetHist', 'COLUMN', N'ProfileTranType'
GO
EXEC sp_addextendedproperty N'MS_Description', N'A/T', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileCommSetHist', 'COLUMN', N'RecStatus'
GO
EXEC sp_addextendedproperty N'MS_Description', N'RollTypeGroup: 股本CAPTITAL/現金CASH/簽碼CHIP', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileCommSetHist', 'COLUMN', N'RollTypeGroup'
GO
EXEC sp_addextendedproperty N'MS_Description', N'0沒有更新, 按Save時, 如果沒有Record更新, 就會將對應的最大的一層Set這個
1直接更新,
2下一層關聯更新,
3上一層缺的補充.', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileCommSetHist', 'COLUMN', N'UpdDataAction'
GO
EXEC sp_addextendedproperty N'MS_Description', N'更新來源
SC_API1/2/3/4,
ACTION_CONDSET,
IMPORT: 數據導入', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileCommSetHist', 'COLUMN', N'UpdDataSource'
GO
EXEC sp_addextendedproperty N'MS_Description', N'更新日期', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileCommSetHist', 'COLUMN', N'UpdDT'
GO
EXEC sp_addextendedproperty N'MS_Description', N'一次更新一個 Guild', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileCommSetHist', 'COLUMN', N'UpdUUID'
GO
EXEC sp_addextendedproperty N'MS_Description', N'N基本或Y進階', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileCommSetHist', 'COLUMN', N'UseAdvanced'
GO

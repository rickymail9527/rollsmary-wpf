CREATE TABLE [dbo].[BlackListTranLog]
(
[RowID] [bigint] NOT NULL,
[CrtTimestamp] [datetime2] NOT NULL CONSTRAINT [DF_CustBlackListTranLog_CrtTimestamp] DEFAULT ([dbo].[fnUTC8Now]()),
[CompNo] [int] NOT NULL CONSTRAINT [DF_CustBlackListTranLog_CompNo] DEFAULT ((0)),
[CageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CustBlackListTranLog_CageCodeIn] DEFAULT (''),
[AgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CustBlackListTranLog_AgentCodeIn] DEFAULT (''),
[LogType] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CustBlackListTranLog_LogType] DEFAULT (''),
[CustFromDB] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CustBlackListTranLog_CustFromDB] DEFAULT (''),
[CustomerRID] [bigint] NOT NULL CONSTRAINT [DF_CustBlackListTranLog_CustomerRID] DEFAULT ((0)),
[BlackListRID] [bigint] NOT NULL CONSTRAINT [DF_CustBlackListTranLog_CustBlackListRID] DEFAULT ((0)),
[BlackListType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CustBlackListTranLog_BlackListType] DEFAULT (''),
[LogTransferType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CustBlackListTranLog_LogTranType] DEFAULT (''),
[LogFinancialTranType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CustBlackListTranLog_LogFinancialTranType] DEFAULT (''),
[LogActionType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CustBlackListTranLog_LogActionType] DEFAULT (''),
[LogTranType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CustBlackListTranLog_LogTranType_1] DEFAULT (''),
[UUID] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CustBlackListTranLog_UUID] DEFAULT (''),
[TranNo] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CustBlackListTranLog_TranNo] DEFAULT (''),
[LogCondition] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CustBlackListTranLog_LogCondition] DEFAULT (''),
[AgentCName] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CustBlackListTranLog_CustCName1_1] DEFAULT (''),
[AgentEName] [nvarchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CustBlackListTranLog_CustEName1_1] DEFAULT (''),
[AgentIDType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CustBlackListTranLog_CustIDType1_1] DEFAULT (''),
[AgentIDNo] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CustBlackListTranLog_CustIDNo1_1] DEFAULT (''),
[AgentBirthDate] [date] NULL,
[CustCName] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CustBlackListTranLog_CustCName] DEFAULT (''),
[CustEName] [nvarchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CustBlackListTranLog_CustEName] DEFAULT (''),
[CustIDType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CustBlackListTranLog_IDType] DEFAULT (''),
[CustIDNo] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CustBlackListTranLog_IDNo] DEFAULT (''),
[CustBirthDate] [date] NULL,
[BlackListName] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CustBlackListTranLog_CustCName1] DEFAULT (''),
[BlackListTransliterate] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CustBlackListTranLog_CustEName1] DEFAULT (''),
[BlackListNationality] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_BlackListTranLog_BlackListNationality] DEFAULT (''),
[BlackListIDTypeName] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CustBlackListTranLog_CustIDType1] DEFAULT (''),
[BlackListIDNo] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CustBlackListTranLog_CustIDNo1] DEFAULT (''),
[BlackListBirthDate] [date] NULL,
[AuthBy] [bigint] NOT NULL CONSTRAINT [DF_CustBlackListTranLog_AuthBy] DEFAULT ((0)),
[UpdBy] [bigint] NOT NULL CONSTRAINT [DF_CustBlackListTranLog_UpdBy] DEFAULT ((0)),
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF_CustBlackListTranLog_UpdDT] DEFAULT ([dbo].[fnUTC8Now]())
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[BlackListTranLog] ADD CONSTRAINT [PK_CustBlackListTranLog] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
EXEC sp_addextendedproperty N'MS_Description', N'戶口出生日期', 'SCHEMA', N'dbo', 'TABLE', N'BlackListTranLog', 'COLUMN', N'AgentBirthDate'
GO
EXEC sp_addextendedproperty N'MS_Description', N'戶口名稱', 'SCHEMA', N'dbo', 'TABLE', N'BlackListTranLog', 'COLUMN', N'AgentCName'
GO
EXEC sp_addextendedproperty N'MS_Description', N'代理 ', 'SCHEMA', N'dbo', 'TABLE', N'BlackListTranLog', 'COLUMN', N'AgentCodeIn'
GO
EXEC sp_addextendedproperty N'MS_Description', N'戶口英文名稱', 'SCHEMA', N'dbo', 'TABLE', N'BlackListTranLog', 'COLUMN', N'AgentEName'
GO
EXEC sp_addextendedproperty N'MS_Description', N'戶口證件號碼', 'SCHEMA', N'dbo', 'TABLE', N'BlackListTranLog', 'COLUMN', N'AgentIDNo'
GO
EXEC sp_addextendedproperty N'MS_Description', N'戶口證件類型', 'SCHEMA', N'dbo', 'TABLE', N'BlackListTranLog', 'COLUMN', N'AgentIDType'
GO
EXEC sp_addextendedproperty N'MS_Description', N'授權人', 'SCHEMA', N'dbo', 'TABLE', N'BlackListTranLog', 'COLUMN', N'AuthBy'
GO
EXEC sp_addextendedproperty N'MS_Description', N'黑名單出生日期', 'SCHEMA', N'dbo', 'TABLE', N'BlackListTranLog', 'COLUMN', N'BlackListBirthDate'
GO
EXEC sp_addextendedproperty N'MS_Description', N'黑名單證件號碼', 'SCHEMA', N'dbo', 'TABLE', N'BlackListTranLog', 'COLUMN', N'BlackListIDNo'
GO
EXEC sp_addextendedproperty N'MS_Description', N'黑名單證件類型(Input text)', 'SCHEMA', N'dbo', 'TABLE', N'BlackListTranLog', 'COLUMN', N'BlackListIDTypeName'
GO
EXEC sp_addextendedproperty N'MS_Description', N'黑名單名稱', 'SCHEMA', N'dbo', 'TABLE', N'BlackListTranLog', 'COLUMN', N'BlackListName'
GO
EXEC sp_addextendedproperty N'MS_Description', N'黑名單國籍', 'SCHEMA', N'dbo', 'TABLE', N'BlackListTranLog', 'COLUMN', N'BlackListNationality'
GO
EXEC sp_addextendedproperty N'MS_Description', N'黑名單RID:  BlackList.RowID', 'SCHEMA', N'dbo', 'TABLE', N'BlackListTranLog', 'COLUMN', N'BlackListRID'
GO
EXEC sp_addextendedproperty N'MS_Description', N'黑名單譯音', 'SCHEMA', N'dbo', 'TABLE', N'BlackListTranLog', 'COLUMN', N'BlackListTransliterate'
GO
EXEC sp_addextendedproperty N'MS_Description', N'黑名單類型', 'SCHEMA', N'dbo', 'TABLE', N'BlackListTranLog', 'COLUMN', N'BlackListType'
GO
EXEC sp_addextendedproperty N'MS_Description', N'交易場館CageCodeIn', 'SCHEMA', N'dbo', 'TABLE', N'BlackListTranLog', 'COLUMN', N'CageCodeIn'
GO
EXEC sp_addextendedproperty N'MS_Description', N'交易場館', 'SCHEMA', N'dbo', 'TABLE', N'BlackListTranLog', 'COLUMN', N'CompNo'
GO
EXEC sp_addextendedproperty N'MS_Description', N'客人出生日期', 'SCHEMA', N'dbo', 'TABLE', N'BlackListTranLog', 'COLUMN', N'CustBirthDate'
GO
EXEC sp_addextendedproperty N'MS_Description', N'中文名稱', 'SCHEMA', N'dbo', 'TABLE', N'BlackListTranLog', 'COLUMN', N'CustCName'
GO
EXEC sp_addextendedproperty N'MS_Description', N'英文名稱', 'SCHEMA', N'dbo', 'TABLE', N'BlackListTranLog', 'COLUMN', N'CustEName'
GO
EXEC sp_addextendedproperty N'MS_Description', N'RollsMary/SUNERP', 'SCHEMA', N'dbo', 'TABLE', N'BlackListTranLog', 'COLUMN', N'CustFromDB'
GO
EXEC sp_addextendedproperty N'MS_Description', N'證件號碼', 'SCHEMA', N'dbo', 'TABLE', N'BlackListTranLog', 'COLUMN', N'CustIDNo'
GO
EXEC sp_addextendedproperty N'MS_Description', N'客人證件類型', 'SCHEMA', N'dbo', 'TABLE', N'BlackListTranLog', 'COLUMN', N'CustIDType'
GO
EXEC sp_addextendedproperty N'MS_Description', N'RollsMary.dbo.mCustomer/SUNERP.dbo.Customer --> RowID', 'SCHEMA', N'dbo', 'TABLE', N'BlackListTranLog', 'COLUMN', N'CustomerRID'
GO
EXEC sp_addextendedproperty N'MS_Description', N'動作', 'SCHEMA', N'dbo', 'TABLE', N'BlackListTranLog', 'COLUMN', N'LogActionType'
GO
EXEC sp_addextendedproperty N'MS_Description', N'LogCondition: IDNO,  NAME, BIRTHDATE ,  1.姓名+證件號碼+出生日期 : NAME_IDNO_BIRTHDATE   2.證件號碼 IDNO 3.姓名+證件號碼 NAME_IDNO  4.姓名+出生日期: NAME_BIRTHDATE  5.姓名 NAME	', 'SCHEMA', N'dbo', 'TABLE', N'BlackListTranLog', 'COLUMN', N'LogCondition'
GO
EXEC sp_addextendedproperty N'MS_Description', N'資金流(存卡/存單/月息單...)', 'SCHEMA', N'dbo', 'TABLE', N'BlackListTranLog', 'COLUMN', N'LogFinancialTranType'
GO
EXEC sp_addextendedproperty N'MS_Description', N'LogTransferType 交易類型:  綜合理財 FINANCIAL_CENTRE/綜合借貸 MARKER/場面 PIT', 'SCHEMA', N'dbo', 'TABLE', N'BlackListTranLog', 'COLUMN', N'LogTransferType'
GO
EXEC sp_addextendedproperty N'MS_Description', N'LogTranType: eChipTran.wTranType/eIOUTran.wTranType	', 'SCHEMA', N'dbo', 'TABLE', N'BlackListTranLog', 'COLUMN', N'LogTranType'
GO
EXEC sp_addextendedproperty N'MS_Description', N'戶口AGENT/', 'SCHEMA', N'dbo', 'TABLE', N'BlackListTranLog', 'COLUMN', N'LogType'
GO
EXEC sp_addextendedproperty N'MS_Description', N'黑名HIT中的交易Log', 'SCHEMA', N'dbo', 'TABLE', N'BlackListTranLog', 'COLUMN', N'RowID'
GO
EXEC sp_addextendedproperty N'MS_Description', N'交易編號', 'SCHEMA', N'dbo', 'TABLE', N'BlackListTranLog', 'COLUMN', N'TranNo'
GO
EXEC sp_addextendedproperty N'MS_Description', N'經手人', 'SCHEMA', N'dbo', 'TABLE', N'BlackListTranLog', 'COLUMN', N'UpdBy'
GO
EXEC sp_addextendedproperty N'MS_Description', N'更新日期', 'SCHEMA', N'dbo', 'TABLE', N'BlackListTranLog', 'COLUMN', N'UpdDT'
GO
EXEC sp_addextendedproperty N'MS_Description', N'交易GUID', 'SCHEMA', N'dbo', 'TABLE', N'BlackListTranLog', 'COLUMN', N'UUID'
GO

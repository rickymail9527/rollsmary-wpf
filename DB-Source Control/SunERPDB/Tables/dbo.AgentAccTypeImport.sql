CREATE TABLE [dbo].[AgentAccTypeImport]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[CrtTimestamp] [datetime2] NOT NULL CONSTRAINT [DF_AgentAccTypeImport_CrtTimestamp] DEFAULT ([dbo].[fnUTC8Now]()),
[UpdBy] [bigint] NOT NULL CONSTRAINT [DF_AgentAccTypeImport_UpdBy] DEFAULT ((0)),
[ImportKey] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentAccTypeImport_ImportKey] DEFAULT (''),
[BatchNo] [int] NOT NULL CONSTRAINT [DF_AgentAccTypeImport_BatchNo] DEFAULT ((0)),
[TotalImportData] [int] NOT NULL CONSTRAINT [DF_AgentAccTypeImport_TotalImportData] DEFAULT ((0)),
[ImportOrgData] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentAccTypeImport_ImportOrgData] DEFAULT (''),
[ImportPreData] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentAccTypeImport_ImportPreData] DEFAULT (''),
[ImportData] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentAccTypeImport_ImportData] DEFAULT ('')
)
GO
ALTER TABLE [dbo].[AgentAccTypeImport] ADD CONSTRAINT [PK_AgentAccTypeImport] PRIMARY KEY CLUSTERED  ([RowID])
GO
EXEC sp_addextendedproperty N'MS_Description', N'eAgentAccountTypeTranV2.wBatchNo', 'SCHEMA', N'dbo', 'TABLE', N'AgentAccTypeImport', 'COLUMN', N'BatchNo'
GO
EXEC sp_addextendedproperty N'MS_Description', N'最終匯入更新到AgentAccType的Data OP#35292 ', 'SCHEMA', N'dbo', 'TABLE', N'AgentAccTypeImport', 'COLUMN', N'ImportData'
GO
EXEC sp_addextendedproperty N'MS_Description', N'匯入Key 
AATI(順序號)_yyyyMMDD_(每天順序號)_數量', 'SCHEMA', N'dbo', 'TABLE', N'AgentAccTypeImport', 'COLUMN', N'ImportKey'
GO
EXEC sp_addextendedproperty N'MS_Description', N'匯入原始Data Json', 'SCHEMA', N'dbo', 'TABLE', N'AgentAccTypeImport', 'COLUMN', N'ImportOrgData'
GO
EXEC sp_addextendedproperty N'MS_Description', N'匯入Data Preview Json
(對比Db，Check是否可以特批等)', 'SCHEMA', N'dbo', 'TABLE', N'AgentAccTypeImport', 'COLUMN', N'ImportPreData'
GO
EXEC sp_addextendedproperty N'MS_Description', N'OP#35292', 'SCHEMA', N'dbo', 'TABLE', N'AgentAccTypeImport', 'COLUMN', N'RowID'
GO
EXEC sp_addextendedproperty N'MS_Description', N'匯入總數', 'SCHEMA', N'dbo', 'TABLE', N'AgentAccTypeImport', 'COLUMN', N'TotalImportData'
GO
EXEC sp_addextendedproperty N'MS_Description', N'經手人', 'SCHEMA', N'dbo', 'TABLE', N'AgentAccTypeImport', 'COLUMN', N'UpdBy'
GO

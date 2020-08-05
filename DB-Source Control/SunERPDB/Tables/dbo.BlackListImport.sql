CREATE TABLE [dbo].[BlackListImport]
(
[RowID] [bigint] NOT NULL CONSTRAINT [DF_BlackListImport_RowID] DEFAULT ((0)),
[CrtTimestamp] [datetime2] NOT NULL CONSTRAINT [DF_BlackListImport_CrtTimestamp] DEFAULT ([dbo].[fnUTC8Now]()),
[UpdBy] [bigint] NOT NULL CONSTRAINT [DF_BlackListImport_UpdBy] DEFAULT ((0)),
[BatchNo] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_BlackListImport_BatchNo] DEFAULT (''),
[TotalImportData] [int] NOT NULL CONSTRAINT [DF_BlackListImport_TotalImportData] DEFAULT ((0)),
[TotalClearData] [int] NOT NULL CONSTRAINT [DF_BlackListImport_TotalClearData] DEFAULT ((0)),
[ImportOrgData] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[ImportData] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[ClearData] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
)
GO
ALTER TABLE [dbo].[BlackListImport] ADD CONSTRAINT [PK_BlackListImport] PRIMARY KEY CLUSTERED  ([RowID])
GO
EXEC sp_addextendedproperty N'MS_Description', N'匯入批號', 'SCHEMA', N'dbo', 'TABLE', N'BlackListImport', 'COLUMN', N'BatchNo'
GO
EXEC sp_addextendedproperty N'MS_Description', N'匯入時Clear 的Data', 'SCHEMA', N'dbo', 'TABLE', N'BlackListImport', 'COLUMN', N'ClearData'
GO
EXEC sp_addextendedproperty N'MS_Description', N'匯入到BlackList的Json(可以用于之後對比更新了哪些Data)', 'SCHEMA', N'dbo', 'TABLE', N'BlackListImport', 'COLUMN', N'ImportData'
GO
EXEC sp_addextendedproperty N'MS_Description', N'匯入原始Data Json', 'SCHEMA', N'dbo', 'TABLE', N'BlackListImport', 'COLUMN', N'ImportOrgData'
GO
EXEC sp_addextendedproperty N'MS_Description', N'黑名單匯入 From OP#35169:', 'SCHEMA', N'dbo', 'TABLE', N'BlackListImport', 'COLUMN', N'RowID'
GO
EXEC sp_addextendedproperty N'MS_Description', N'匯入時Clear總數', 'SCHEMA', N'dbo', 'TABLE', N'BlackListImport', 'COLUMN', N'TotalClearData'
GO
EXEC sp_addextendedproperty N'MS_Description', N'匯入總數', 'SCHEMA', N'dbo', 'TABLE', N'BlackListImport', 'COLUMN', N'TotalImportData'
GO
EXEC sp_addextendedproperty N'MS_Description', N'經手人', 'SCHEMA', N'dbo', 'TABLE', N'BlackListImport', 'COLUMN', N'UpdBy'
GO

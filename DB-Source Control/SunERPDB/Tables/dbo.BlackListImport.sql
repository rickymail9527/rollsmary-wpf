CREATE TABLE [dbo].[BlackListImport]
(
[RowID] [bigint] NOT NULL,
[CrtTimestamp] [datetime2] NOT NULL,
[UpdBy] [bigint] NOT NULL,
[BatchNo] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[ImportOrgData] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[ImportData] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[ClearData] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[BlackListImport] ADD CONSTRAINT [PK_BlackListImport] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
EXEC sp_addextendedproperty N'MS_Description', N'匯入批號', 'SCHEMA', N'dbo', 'TABLE', N'BlackListImport', 'COLUMN', N'BatchNo'
GO
EXEC sp_addextendedproperty N'MS_Description', N'匯入時Clear 的Data', 'SCHEMA', N'dbo', 'TABLE', N'BlackListImport', 'COLUMN', N'ClearData'
GO
EXEC sp_addextendedproperty N'MS_Description', N'匯入到BlackList的Json(可以用于之後對比更新了哪些Data)', 'SCHEMA', N'dbo', 'TABLE', N'BlackListImport', 'COLUMN', N'ImportData'
GO
EXEC sp_addextendedproperty N'MS_Description', N'匯入原始Data Json', 'SCHEMA', N'dbo', 'TABLE', N'BlackListImport', 'COLUMN', N'ImportOrgData'
GO

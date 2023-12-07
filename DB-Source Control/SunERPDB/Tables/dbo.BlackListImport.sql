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

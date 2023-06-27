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

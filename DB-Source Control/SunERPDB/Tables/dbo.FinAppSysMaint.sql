CREATE TABLE [dbo].[FinAppSysMaint]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[IsMaintenance] [bit] NOT NULL CONSTRAINT [DF_FinAppSysMaint_IsMaintenance] DEFAULT ((0)),
[DataJson] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_FinAppSysMaint_DataJson] DEFAULT (N'[]'),
[UpdDT] [datetime2] NOT NULL
)
GO
ALTER TABLE [dbo].[FinAppSysMaint] ADD CONSTRAINT [PK_FinAppSysMaint] PRIMARY KEY CLUSTERED  ([RowID])
GO

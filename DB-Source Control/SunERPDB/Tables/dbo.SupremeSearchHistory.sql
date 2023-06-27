CREATE TABLE [dbo].[SupremeSearchHistory]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[DialCode] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[Tel] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[RecType] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[HistoryJson] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[UpdDT] [datetime2] NOT NULL
)
GO
ALTER TABLE [dbo].[SupremeSearchHistory] ADD CONSTRAINT [PK_SupremeSearchHistory] PRIMARY KEY CLUSTERED ([RowID])
GO

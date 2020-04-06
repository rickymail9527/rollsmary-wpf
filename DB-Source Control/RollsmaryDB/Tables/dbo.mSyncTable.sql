CREATE TABLE [dbo].[mSyncTable]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wTable] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mSyncTable] ADD CONSTRAINT [PK_mSyncTable] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

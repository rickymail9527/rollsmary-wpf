CREATE TABLE [dbo].[eSqlDependencyNotice]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wTableName] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRefRID] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eSqlDependencyNotice] ADD CONSTRAINT [PK_eSqlDependencyNotice] PRIMARY KEY CLUSTERED  ([wTableName], [wUpdDt], [RowID]) ON [OLTP_DFG]
GO

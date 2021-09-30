CREATE TABLE [dbo].[mDomain]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wDomain] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wGUID] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mDomain] ADD CONSTRAINT [PK_mDomain] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

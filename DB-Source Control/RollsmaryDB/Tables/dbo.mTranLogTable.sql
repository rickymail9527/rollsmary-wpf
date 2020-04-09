CREATE TABLE [dbo].[mTranLogTable]
(
[RowID] [int] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[wDataCode] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCName] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wEName] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wSort] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mTranLogTable] ADD CONSTRAINT [PK_mTranLogTable] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

CREATE TABLE [dbo].[mFunctionNaming]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wCode] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCName] [nvarchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mFunctionNaming] ADD CONSTRAINT [PK_mFunctionNaming] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

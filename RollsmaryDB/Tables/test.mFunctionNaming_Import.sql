CREATE TABLE [test].[mFunctionNaming_Import]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wCode] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCName] [nvarchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [PRIMARY]
GO
ALTER TABLE [test].[mFunctionNaming_Import] ADD CONSTRAINT [PK_mFunctionNaming] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO

CREATE TABLE [dbo].[mFunctionSearchPanel]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wFunctionCd] [varchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wFieldName] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wFieldText] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wSeq] [int] NOT NULL,
[wType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wDefaultValue] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wVisDefault] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCanHidden] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wHasCondition] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCondition] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wListOpt] [varchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mFunctionSearchPanel] ADD CONSTRAINT [PK_mFunctionSearchPanel] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

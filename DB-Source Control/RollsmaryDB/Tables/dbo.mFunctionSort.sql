CREATE TABLE [dbo].[mFunctionSort]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wFunctionCd] [varchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wDataType] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wDefaultSort] [varchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAvailableSort] [varchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mFunctionSort_wAvailableSort] DEFAULT ('')
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mFunctionSort] ADD CONSTRAINT [PK_mFunctionSort] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

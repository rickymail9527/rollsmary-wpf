CREATE TABLE [qa].[mAutoGenData]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wType] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wProcedureName] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wParam] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mAutoGenData_wParam] DEFAULT (''),
[wSeq] [int] NOT NULL,
[wDesc] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wStatus] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL
) ON [PRIMARY] TEXTIMAGE_ON [OLTP_DFG]
GO
ALTER TABLE [qa].[mAutoGenData] ADD CONSTRAINT [PK_mAutoGenData] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO

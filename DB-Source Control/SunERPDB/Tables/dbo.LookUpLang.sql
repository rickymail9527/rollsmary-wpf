CREATE TABLE [dbo].[LookUpLang]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[RecType] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[RecCode] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Title] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Lang] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF_LookUpLang_RecStatus] DEFAULT ('A')
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[LookUpLang] ADD CONSTRAINT [PK_LookUpLang] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

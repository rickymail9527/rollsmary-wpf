CREATE TABLE [dbo].[FinanceAppsCageInfo]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[CompNo] [int] NOT NULL,
[CageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[CageName] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_FinanceAppsCageInfo_CageName] DEFAULT (''),
[CageAddress] [nvarchar] (2000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[CageDesc] [nvarchar] (2000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[Lang] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[SysStatus] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[UpdBy] [bigint] NOT NULL,
[UpdDt] [datetime2] NOT NULL
)
GO
ALTER TABLE [dbo].[FinanceAppsCageInfo] ADD CONSTRAINT [PK__FinanceA__FFEE745149A2ABE8] PRIMARY KEY CLUSTERED  ([RowID])
GO

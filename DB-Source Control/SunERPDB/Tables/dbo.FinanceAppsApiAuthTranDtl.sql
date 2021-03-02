CREATE TABLE [dbo].[FinanceAppsApiAuthTranDtl]
(
[RowID] [bigint] NOT NULL,
[RefRowID] [bigint] NOT NULL,
[ProcessID] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[StartDateTime] [datetime2] NOT NULL,
[QueryStr] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL
)
GO
ALTER TABLE [dbo].[FinanceAppsApiAuthTranDtl] ADD CONSTRAINT [PK_FinanceAppsApiAuthTranDtl] PRIMARY KEY CLUSTERED  ([RowID])
GO

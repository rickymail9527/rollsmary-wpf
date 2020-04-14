CREATE TABLE [dbo].[HierarchyGlobalManager]
(
[RowID] [bigint] NOT NULL,
[UserRID] [bigint] NULL,
[Role] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[CrtBy] [bigint] NULL,
[CrtDT] [datetime2] NULL,
[UpdBy] [bigint] NULL,
[UpdDT] [datetime2] NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[HierarchyGlobalManager] ADD CONSTRAINT [PK__Hierarch__FFEE74517EFCD587] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

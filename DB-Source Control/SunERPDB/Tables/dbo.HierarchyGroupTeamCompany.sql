CREATE TABLE [dbo].[HierarchyGroupTeamCompany]
(
[RowID] [bigint] NOT NULL,
[TeamRID] [bigint] NOT NULL,
[CompNo] [int] NOT NULL,
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[UpdBy] [bigint] NOT NULL,
[UpdDT] [datetime2] NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[HierarchyGroupTeamCompany] ADD CONSTRAINT [PK__Hierarch__FFEE74516E37A98D] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

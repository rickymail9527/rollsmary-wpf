CREATE TABLE [dbo].[HierarchyGroupTeamMember]
(
[RowID] [bigint] NOT NULL,
[TeamRID] [bigint] NOT NULL,
[UserRID] [bigint] NOT NULL,
[Role] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[CrtBy] [bigint] NOT NULL,
[CrtDT] [datetime2] NOT NULL,
[UpdBy] [bigint] NOT NULL,
[UpdDT] [datetime2] NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[HierarchyGroupTeamMember] ADD CONSTRAINT [PK__Hierarch__FFEE745197AD41EC] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

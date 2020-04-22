CREATE TABLE [dbo].[HierarchyGroupTeam]
(
[RowID] [bigint] NOT NULL,
[GUID] [uniqueidentifier] NOT NULL,
[CName] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[EName] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[UpLvlTeamRID] [bigint] NOT NULL,
[Level] [int] NOT NULL,
[GroupRID] [bigint] NOT NULL,
[Type] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[CrtBy] [bigint] NOT NULL,
[CrtDT] [datetime2] NOT NULL,
[UpdBy] [bigint] NOT NULL,
[UpdDT] [datetime2] NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[HierarchyGroupTeam] ADD CONSTRAINT [PK__Hierarch__FFEE7451A2D8D9C2] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

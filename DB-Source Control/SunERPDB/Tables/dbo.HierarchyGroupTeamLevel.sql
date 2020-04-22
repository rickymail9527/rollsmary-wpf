CREATE TABLE [dbo].[HierarchyGroupTeamLevel]
(
[RowID] [bigint] NOT NULL,
[TeamRID] [bigint] NOT NULL,
[UpLvlTeamRID] [bigint] NOT NULL,
[Level] [int] NOT NULL,
[GroupRID] [bigint] NOT NULL,
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[UpdBy] [bigint] NOT NULL,
[UpdDT] [datetime2] NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[HierarchyGroupTeamLevel] ADD CONSTRAINT [PK__Hierarch__FFEE7451812CFAFE] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

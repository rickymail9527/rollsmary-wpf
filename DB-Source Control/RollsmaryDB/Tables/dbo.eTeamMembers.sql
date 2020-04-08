CREATE TABLE [dbo].[eTeamMembers]
(
[RowID] [bigint] NOT NULL,
[wTeamRID] [bigint] NOT NULL,
[wUsrRID] [bigint] NOT NULL,
[wCreateDt] [datetime2] NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wYearMth] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eTeamMembers_wYearMth] DEFAULT (''),
[wOrgRID] [bigint] NOT NULL CONSTRAINT [DF_eTeamMembers_wOrgRID] DEFAULT ((0)),
[wRole] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eTeamMembers_wRole] DEFAULT ('MEMBER')
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[eTeamMembers] ADD CONSTRAINT [PK_eTeamMembers] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [PI_eTeamMembers01] ON [dbo].[eTeamMembers] ([wStatus], [wYearMth], [wOrgRID]) INCLUDE ([wRole], [wTeamRID], [wUsrRID]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
EXEC sp_addextendedproperty N'MS_Description', N'Empty String = Current', 'SCHEMA', N'dbo', 'TABLE', N'eTeamMembers', 'COLUMN', N'wYearMth'
GO

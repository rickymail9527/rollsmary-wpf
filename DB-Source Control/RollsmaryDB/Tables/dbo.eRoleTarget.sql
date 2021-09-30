CREATE TABLE [dbo].[eRoleTarget]
(
[RowID] [bigint] NOT NULL,
[wCurDateTime] [datetime2] NOT NULL,
[wDeptRid] [bigint] NOT NULL,
[wRole] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wYearMth] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wType] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wTarget] [decimal] (18, 4) NOT NULL,
[wPoint] [int] NOT NULL CONSTRAINT [DF_eRoleTarget_wPoint] DEFAULT ((0)),
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eRoleTarget_wStatus] DEFAULT ('A'),
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wGroupID] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eRoleTarget_wGroupID] DEFAULT ('')
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eRoleTarget] ADD CONSTRAINT [PK_eRoleTarget] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

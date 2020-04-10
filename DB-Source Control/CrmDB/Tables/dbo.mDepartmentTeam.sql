CREATE TABLE [dbo].[mDepartmentTeam]
(
[RowID] [bigint] NOT NULL,
[wCode] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wName] [nvarchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wDepartment] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRegion] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wSeqNo] [int] NOT NULL,
[wCrtDt] [datetime2] NOT NULL,
[wCrtBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL
) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[mDepartmentTeam] ADD CONSTRAINT [PK_mDepartmentTeam] PRIMARY KEY CLUSTERED  ([RowID]) ON [CRM_DATA]
GO

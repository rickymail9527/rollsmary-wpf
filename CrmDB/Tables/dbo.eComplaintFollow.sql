CREATE TABLE [dbo].[eComplaintFollow]
(
[RowID] [bigint] NOT NULL,
[wComplaintRid] [bigint] NOT NULL,
[wTranDt] [datetime2] NOT NULL,
[wFollowBy] [bigint] NOT NULL,
[wFollowDeptCd] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wContent] [nvarchar] (2000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wSolveDt] [datetime2] NULL,
[wSolveContent] [nvarchar] (2000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wPreventContent] [nvarchar] (2000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCrtDt] [datetime2] NOT NULL,
[wCrtBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL
) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[eComplaintFollow] ADD CONSTRAINT [PK_eComplaintFollow] PRIMARY KEY CLUSTERED  ([RowID]) ON [CRM_DATA]
GO

CREATE TABLE [dbo].[mCustomQueryTargetGroup]
(
[RowID] [bigint] NOT NULL,
[wCustomQueryRid] [bigint] NOT NULL,
[wTargetGroupTable] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wTargetGroupRid] [bigint] NOT NULL,
[wIsDefault] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mCustomQueryTargetGroup_wIsDefault] DEFAULT ('N'),
[wCrtBy] [bigint] NOT NULL,
[wCrtDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL
) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[mCustomQueryTargetGroup] ADD CONSTRAINT [PK_mCustomQueryTargetGroup] PRIMARY KEY CLUSTERED  ([RowID]) ON [CRM_DATA]
GO

CREATE TABLE [dbo].[mAllotmentGroupDtl]
(
[RowID] [bigint] NOT NULL,
[wAllotmentGroupRid] [bigint] NOT NULL,
[wCounterRid] [bigint] NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCrtDt] [datetime2] NOT NULL,
[wCrtBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL
) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[mAllotmentGroupDtl] ADD CONSTRAINT [PK_mAllotmentGroupDtl] PRIMARY KEY CLUSTERED  ([RowID]) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[mAllotmentGroupDtl] ADD CONSTRAINT [FK_mAllotmentGroupDtl_mAllotmentGroup] FOREIGN KEY ([wAllotmentGroupRid]) REFERENCES [dbo].[mAllotmentGroup] ([RowID])
GO

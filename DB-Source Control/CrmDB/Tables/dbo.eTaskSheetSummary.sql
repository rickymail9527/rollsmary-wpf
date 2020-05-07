CREATE TABLE [dbo].[eTaskSheetSummary]
(
[wRelatedType] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRelatedRid] [bigint] NOT NULL,
[wLatestFollowUpBy] [bigint] NULL,
[wLatestFollowUpDt] [datetime2] NULL,
[wLatestUpdBy] [bigint] NOT NULL,
[wLatestUpdDt] [datetime2] NOT NULL
) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[eTaskSheetSummary] ADD CONSTRAINT [PK_eTaskSheetSummary_1] PRIMARY KEY CLUSTERED  ([wRelatedType], [wRelatedRid]) ON [CRM_DATA]
GO

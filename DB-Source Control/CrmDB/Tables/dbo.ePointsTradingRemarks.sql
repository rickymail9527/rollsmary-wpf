CREATE TABLE [dbo].[ePointsTradingRemarks]
(
[RowID] [bigint] NOT NULL,
[wPointsTradingRid] [bigint] NOT NULL,
[wRemarks] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCrtBy] [bigint] NOT NULL,
[wCrtDt] [datetime2] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL
) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[ePointsTradingRemarks] ADD CONSTRAINT [PK_ePointsTradingRemark] PRIMARY KEY CLUSTERED  ([RowID]) ON [CRM_DATA]
GO

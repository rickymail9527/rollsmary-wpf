CREATE TABLE [dbo].[eUserReadLog]
(
[wADAccount] [varchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wTable] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wTableRid] [bigint] NOT NULL,
[wLatestLogRid] [bigint] NULL,
[wLatestDt] [datetime2] NULL
) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[eUserReadLog] ADD CONSTRAINT [PK__eUserRea__9177B9AC152875F5] PRIMARY KEY CLUSTERED  ([wADAccount], [wTable], [wTableRid]) ON [CRM_DATA]
GO

CREATE TABLE [dbo].[mPersonPerference]
(
[RowID] [bigint] NOT NULL,
[wPersonRid] [bigint] NOT NULL,
[wPerferenceType] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wPerferenceSubType] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRemark] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wSeqNo] [int] NOT NULL,
[wCrtDt] [datetime2] NOT NULL,
[wCrtBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL
) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[mPersonPerference] ADD CONSTRAINT [PK_mPersonPerference] PRIMARY KEY CLUSTERED  ([RowID]) ON [CRM_DATA]
GO

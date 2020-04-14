CREATE TABLE [dbo].[mShowCategory]
(
[RowID] [bigint] NOT NULL,
[wShowCat] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCode] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wSeqNo] [int] NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCrtDt] [datetime2] NOT NULL,
[wCrtBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL
) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[mShowCategory] ADD CONSTRAINT [PK_mShowCategory] PRIMARY KEY CLUSTERED  ([RowID]) ON [CRM_DATA]
GO

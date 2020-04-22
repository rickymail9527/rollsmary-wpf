CREATE TABLE [dbo].[mItemCategory]
(
[RowID] [bigint] NOT NULL,
[wCName] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wEName] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCrtDt] [datetime2] NOT NULL,
[wUpdDt] [datetime2] NOT NULL
) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[mItemCategory] ADD CONSTRAINT [PK_mItemCategory] PRIMARY KEY CLUSTERED  ([RowID]) ON [CRM_DATA]
GO

CREATE TABLE [test].[mItem]
(
[wCategoryRid] [bigint] NOT NULL,
[wCategoryName] [nvarchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wItemName] [nvarchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCurrCode] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wIsSerialItem] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRowId] [int] NOT NULL IDENTITY(1, 1)
) ON [CRM_DATA]
GO
ALTER TABLE [test].[mItem] ADD CONSTRAINT [PK_mItem_1] PRIMARY KEY CLUSTERED  ([wRowId]) ON [CRM_DATA]
GO

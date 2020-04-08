CREATE TABLE [dbo].[mItem]
(
[RowID] [bigint] NOT NULL,
[wCategoryRid] [bigint] NOT NULL,
[wCName] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mItem_wCName] DEFAULT (''),
[wEName] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mItem_wEName] DEFAULT (''),
[wPrice] [decimal] (18, 4) NOT NULL,
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wBarcode] [varchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mItem_wBarcode] DEFAULT (''),
[wIsSerialItem] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mItem_wSerialItem] DEFAULT ('N'),
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mItem_wStatus] DEFAULT ('A'),
[wCrtDt] [datetime2] NOT NULL,
[wUpdDt] [datetime2] NOT NULL
) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[mItem] ADD CONSTRAINT [PK_mItem] PRIMARY KEY CLUSTERED  ([RowID]) ON [CRM_DATA]
GO

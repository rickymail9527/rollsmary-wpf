CREATE TABLE [dbo].[mDistrict]
(
[RowID] [bigint] NOT NULL,
[wCode] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRegion] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wName] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wSeqNo] [int] NOT NULL CONSTRAINT [DF_mDistrict_wSeqNo] DEFAULT ((0)),
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mDistrict_wStatus] DEFAULT ('A'),
[wCrtDt] [datetime2] NOT NULL,
[wCrtBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL
) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[mDistrict] ADD CONSTRAINT [PK_mDistrict] PRIMARY KEY CLUSTERED  ([RowID]) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[mDistrict] ADD CONSTRAINT [IX_mDistrict] UNIQUE NONCLUSTERED  ([wCode]) WITH (FILLFACTOR=100) ON [CRM_IDX]
GO

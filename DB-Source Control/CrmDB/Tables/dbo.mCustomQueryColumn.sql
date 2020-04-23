CREATE TABLE [dbo].[mCustomQueryColumn]
(
[RowID] [bigint] NOT NULL,
[wCustomQueryRid] [bigint] NOT NULL,
[wColumnCode] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wIsVisible] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAllowSelect] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mCustomQueryColumn_wAllowSelect] DEFAULT ('Y'),
[wAllowSortAcsc] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAllowSortDesc] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mCustomQueryColumn_wStatus] DEFAULT ('A'),
[wCrtBy] [bigint] NOT NULL,
[wCrtDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL
) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[mCustomQueryColumn] ADD CONSTRAINT [PK_mCustomQueryColumn] PRIMARY KEY CLUSTERED  ([RowID]) ON [CRM_DATA]
GO

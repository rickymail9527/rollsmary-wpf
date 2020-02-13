CREATE TABLE [dbo].[mCustomQueryFilter]
(
[RowID] [bigint] NOT NULL,
[wCustomQueryRid] [bigint] NOT NULL,
[wFilterCode] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wIsVisible] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wDefaultValue] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mCustomQueryFilter_wDefaultValue] DEFAULT ('DEFAULT'),
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mCustomQueryFilter_wStatus] DEFAULT ('A'),
[wCrtBy] [bigint] NOT NULL,
[wCrtDt] [nchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL
) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[mCustomQueryFilter] ADD CONSTRAINT [PK_mCustomQueryFilter] PRIMARY KEY CLUSTERED  ([RowID]) ON [CRM_DATA]
GO

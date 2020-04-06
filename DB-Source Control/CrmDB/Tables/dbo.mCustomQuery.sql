CREATE TABLE [dbo].[mCustomQuery]
(
[RowID] [bigint] NOT NULL,
[wQueryCd] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wQueryName] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mCustomQuery_wQueryName] DEFAULT (''),
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mCustomQuery_wStatus] DEFAULT ('A'),
[wCrtBy] [bigint] NOT NULL,
[wCrtDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wQueryCategory] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mCustomQuery_wType] DEFAULT ('')
) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[mCustomQuery] ADD CONSTRAINT [PK_mCustomQuery] PRIMARY KEY CLUSTERED  ([RowID]) ON [CRM_DATA]
GO

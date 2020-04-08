CREATE TABLE [dbo].[mPreferenceSubtype]
(
[RowID] [bigint] NOT NULL,
[wPreferenceTypeRid] [bigint] NOT NULL,
[wName] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCode] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wStatus] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wSeqNo] [int] NOT NULL,
[wCrtDt] [datetime2] NOT NULL,
[wCrtBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL
) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[mPreferenceSubtype] ADD CONSTRAINT [PK_mPreferenceSubtype] PRIMARY KEY CLUSTERED  ([RowID]) ON [CRM_DATA]
GO

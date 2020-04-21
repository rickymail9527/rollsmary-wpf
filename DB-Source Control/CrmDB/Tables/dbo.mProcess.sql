CREATE TABLE [dbo].[mProcess]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wScopeType] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wProcessType] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCurrectStepValue] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wPreviousStepValue] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wStatus] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mProcess_wStatus] DEFAULT ('A'),
[wUpdDt] [datetime2] NOT NULL,
[wCrtDt] [datetime2] NOT NULL
) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[mProcess] ADD CONSTRAINT [PK_mProcess] PRIMARY KEY CLUSTERED  ([RowID]) ON [CRM_DATA]
GO

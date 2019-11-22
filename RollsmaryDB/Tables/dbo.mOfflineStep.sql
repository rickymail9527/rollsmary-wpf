CREATE TABLE [dbo].[mOfflineStep]
(
[RowID] [bigint] NOT NULL,
[wStepCode] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mOfflineStep_wStepCode] DEFAULT (''),
[wStepDesc] [varchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mOfflineStep_wStepDesc] DEFAULT ('')
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mOfflineStep] ADD CONSTRAINT [PK_mOfflineStep] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

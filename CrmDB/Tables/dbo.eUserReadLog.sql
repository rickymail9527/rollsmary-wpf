CREATE TABLE [dbo].[eUserReadLog]
(
[wADAccount] [varchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wTable] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wTableRid] [bigint] NOT NULL,
[wLatestLogRid] [bigint] NULL,
[wLatestDt] [datetime2] NULL
) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[eUserReadLog] ADD CONSTRAINT [PK__eUserRea__9177B9AC152875F5] PRIMARY KEY CLUSTERED  ([wADAccount], [wTable], [wTableRid]) ON [CRM_DATA]
GO
EXEC sp_addextendedproperty N'MS_Description', N'RollsMary.dbo.mAgent.wADAccount', 'SCHEMA', N'dbo', 'TABLE', N'eUserReadLog', 'COLUMN', N'wADAccount'
GO
EXEC sp_addextendedproperty N'MS_Description', N'最近一次Read record''s datetime', 'SCHEMA', N'dbo', 'TABLE', N'eUserReadLog', 'COLUMN', N'wLatestDt'
GO
EXEC sp_addextendedproperty N'MS_Description', N'最近一次Read record action log''s rowid ', 'SCHEMA', N'dbo', 'TABLE', N'eUserReadLog', 'COLUMN', N'wLatestLogRid'
GO

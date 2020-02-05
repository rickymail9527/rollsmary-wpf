CREATE TABLE [dbo].[mAgentSMSPreference]
(
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wSmsType] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wIsIgnore] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mAgentSMSPreference_wIsIgnore] DEFAULT ('N'),
[wUpdDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL
) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[mAgentSMSPreference] ADD CONSTRAINT [PK_mAgentSMSPreference] PRIMARY KEY CLUSTERED  ([wAgentCodeIn], [wSmsType]) ON [CRM_DATA]
GO
EXEC sp_addextendedproperty N'MS_Description', N'戶口不想接收此訊息, 當 Y 時, 訊息預覽需顯示提示字句', 'SCHEMA', N'dbo', 'TABLE', N'mAgentSMSPreference', 'COLUMN', N'wIsIgnore'
GO

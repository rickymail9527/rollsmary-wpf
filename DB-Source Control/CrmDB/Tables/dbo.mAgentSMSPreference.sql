CREATE TABLE [dbo].[mAgentSMSPreference]
(
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wSmsType] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wIsIgnore] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mAgentSMSPreference_wIsIgnore] DEFAULT ('N'),
[wUpdDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL
)
GO
ALTER TABLE [dbo].[mAgentSMSPreference] ADD CONSTRAINT [PK_mAgentSMSPreference] PRIMARY KEY CLUSTERED  ([wAgentCodeIn], [wSmsType])
GO

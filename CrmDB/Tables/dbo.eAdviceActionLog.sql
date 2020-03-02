CREATE TABLE [dbo].[eAdviceActionLog]
(
[RowID] [bigint] NOT NULL,
[wAdviceRid] [bigint] NOT NULL,
[wAim] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wDate] [date] NOT NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wReceivedBy] [bigint] NOT NULL,
[wReceivedDeptCd] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wType] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wSubType] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wContent] [nvarchar] (2000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wIsHighPriority] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRefNo] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wDealDt] [datetime2] NOT NULL,
[wAdviceStatus] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCrtDt] [datetime2] NOT NULL,
[wCrtBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wRecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wFollowBy] [bigint] NOT NULL CONSTRAINT [DF__eAdviceAc__wFoll__6A882E09] DEFAULT ((0))
) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[eAdviceActionLog] ADD CONSTRAINT [PK__eAdviceL__FFEE74517DC2093E] PRIMARY KEY CLUSTERED  ([RowID]) ON [CRM_DATA]
GO
EXEC sp_addextendedproperty N'MS_Description', N'Log記錄是否有效', 'SCHEMA', N'dbo', 'TABLE', N'eAdviceActionLog', 'COLUMN', N'wRecStatus'
GO

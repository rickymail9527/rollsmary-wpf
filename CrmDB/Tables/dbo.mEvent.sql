CREATE TABLE [dbo].[mEvent]
(
[RowID] [bigint] NOT NULL,
[wName] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wStartDate] [date] NOT NULL,
[wEndDate] [date] NOT NULL,
[wType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mEvent__wType__2F91856D] DEFAULT ('MD'),
[wColorRGB] [varchar] (7) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wStatus] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCrtDt] [datetime2] NOT NULL,
[wCrtBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wCode] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wBookingStartDate] [date] NULL,
[wBookingEndDate] [date] NULL,
[wSunCRMStartDate] [date] NULL,
[wSunCRMEndDate] [date] NULL
) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[mEvent] ADD CONSTRAINT [PK__mEvent__FFEE7451B7560DB5] PRIMARY KEY CLUSTERED  ([RowID]) ON [CRM_DATA]
GO
EXEC sp_addextendedproperty N'MS_Description', N'特別事件，房間可以請求下訂截止日期', 'SCHEMA', N'dbo', 'TABLE', N'mEvent', 'COLUMN', N'wBookingEndDate'
GO
EXEC sp_addextendedproperty N'MS_Description', N'特別事件，房間可以請求下訂開始日期', 'SCHEMA', N'dbo', 'TABLE', N'mEvent', 'COLUMN', N'wBookingStartDate'
GO
EXEC sp_addextendedproperty N'MS_Description', N'特別事件，SunPeople開放時間段', 'SCHEMA', N'dbo', 'TABLE', N'mEvent', 'COLUMN', N'wSunCRMEndDate'
GO
EXEC sp_addextendedproperty N'MS_Description', N'特別事件，SunPeople開放時間段', 'SCHEMA', N'dbo', 'TABLE', N'mEvent', 'COLUMN', N'wSunCRMStartDate'
GO

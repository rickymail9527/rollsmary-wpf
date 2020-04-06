CREATE TABLE [dbo].[eSpecialSMS]
(
[RowID] [bigint] NOT NULL,
[wDate] [date] NOT NULL CONSTRAINT [DF_eSpecialSMS_wDate] DEFAULT ([dbo].[fnUTC8Now]()),
[wSMSType] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eSpecialSMS_wSMSType] DEFAULT (''),
[wSMSGrp] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eSpecialSMS_wSMSGrp] DEFAULT (''),
[wUserType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eSpecialSMS_wUserType] DEFAULT (''),
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eSpecialSMS_wAgentCodeIn] DEFAULT (''),
[wMessage] [nvarchar] (4000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eSpecialSMS_wMessage] DEFAULT (''),
[wSendDateTime] [datetime2] NULL CONSTRAINT [DF_eSpecialSMS_wSendDateTime] DEFAULT ([dbo].[fnUTC8Now]()),
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eSpecialSMS_wStatus] DEFAULT ('A'),
[wUpdBy] [bigint] NOT NULL CONSTRAINT [DF_eSpecialSMS_wUpdBy] DEFAULT (''),
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF_eSpecialSMS_wUpdDt] DEFAULT ([dbo].[fnUTC8Now]()),
[wCurrDateTime] [datetime2] NOT NULL CONSTRAINT [DF_eSpecialSMS_wCurrDateTime] DEFAULT ([dbo].[fnUTC8Now]())
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[eSpecialSMS] ADD CONSTRAINT [PK__eSpecialSMS] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO
EXEC sp_addextendedproperty N'MS_Description', N'agentCodeIn', 'SCHEMA', N'dbo', 'TABLE', N'eSpecialSMS', 'COLUMN', N'wAgentCodeIn'
GO
EXEC sp_addextendedproperty N'MS_Description', N'SMS Date', 'SCHEMA', N'dbo', 'TABLE', N'eSpecialSMS', 'COLUMN', N'wDate'
GO
EXEC sp_addextendedproperty N'MS_Description', N'sms message', 'SCHEMA', N'dbo', 'TABLE', N'eSpecialSMS', 'COLUMN', N'wMessage'
GO
EXEC sp_addextendedproperty N'MS_Description', N'send date time', 'SCHEMA', N'dbo', 'TABLE', N'eSpecialSMS', 'COLUMN', N'wSendDateTime'
GO
EXEC sp_addextendedproperty N'MS_Description', N'sms send group', 'SCHEMA', N'dbo', 'TABLE', N'eSpecialSMS', 'COLUMN', N'wSMSGrp'
GO
EXEC sp_addextendedproperty N'MS_Description', N'sms type ', 'SCHEMA', N'dbo', 'TABLE', N'eSpecialSMS', 'COLUMN', N'wSMSType'
GO
EXEC sp_addextendedproperty N'MS_Description', N'''A = Active, T = Term', 'SCHEMA', N'dbo', 'TABLE', N'eSpecialSMS', 'COLUMN', N'wStatus'
GO
EXEC sp_addextendedproperty N'MS_Description', N'type in mUsrSMSGroup', 'SCHEMA', N'dbo', 'TABLE', N'eSpecialSMS', 'COLUMN', N'wUserType'
GO

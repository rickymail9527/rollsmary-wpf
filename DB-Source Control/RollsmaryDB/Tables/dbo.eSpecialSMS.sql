CREATE TABLE [dbo].[eSpecialSMS]
(
[RowID] [bigint] NOT NULL,
[wDate] [date] NOT NULL CONSTRAINT [DF__eSpecialS__wDate__6D070A06] DEFAULT ([dbo].[fnUTC8Now]()),
[wSMSType] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eSpecialS__wSMST__6DFB2E3F] DEFAULT (''),
[wSMSGrp] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eSpecialS__wSMSG__6EEF5278] DEFAULT (''),
[wUserType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eSpecialS__wUser__6FE376B1] DEFAULT (''),
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eSpecialS__wAgen__70D79AEA] DEFAULT (''),
[wMessage] [nvarchar] (4000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eSpecialS__wMess__71CBBF23] DEFAULT (''),
[wSendDateTime] [datetime2] NULL CONSTRAINT [DF__eSpecialS__wSend__72BFE35C] DEFAULT ([dbo].[fnUTC8Now]()),
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eSpecialS__wStat__73B40795] DEFAULT ('A'),
[wUpdBy] [bigint] NOT NULL CONSTRAINT [DF__eSpecialS__wUpdB__74A82BCE] DEFAULT (''),
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__eSpecialS__wUpdD__759C5007] DEFAULT ([dbo].[fnUTC8Now]()),
[wCurrDateTime] [datetime2] NOT NULL CONSTRAINT [DF__eSpecialS__wCurr__76907440] DEFAULT ([dbo].[fnUTC8Now]())
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eSpecialSMS] ADD CONSTRAINT [PK__eSpecialSMS] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

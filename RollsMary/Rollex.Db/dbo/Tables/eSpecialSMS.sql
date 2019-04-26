CREATE TABLE [dbo].[eSpecialSMS] (
    [RowID]         BIGINT          IDENTITY (1, 1) NOT NULL,
    [wDate]         DATE            CONSTRAINT [DF_eSpecialSMS_wDate] DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wSMSType]      VARCHAR (50)    CONSTRAINT [DF_eSpecialSMS_wSMSType] DEFAULT ('') NOT NULL,
    [wSMSGrp]       VARCHAR (50)    CONSTRAINT [DF_eSpecialSMS_wSMSGrp] DEFAULT ('') NOT NULL,
    [wUserType]     VARCHAR (10)    CONSTRAINT [DF_eSpecialSMS_wUserType] DEFAULT ('') NOT NULL,
    [wAgentCodeIn]  VARCHAR (14)    CONSTRAINT [DF_eSpecialSMS_wAgentCodeIn] DEFAULT ('') NOT NULL,
    [wMessage]      NVARCHAR (4000) CONSTRAINT [DF_eSpecialSMS_wMessage] DEFAULT ('') NOT NULL,
    [wSendDateTime] DATETIME2 (7)   CONSTRAINT [DF_eSpecialSMS_wSendDateTime] DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wStatus]       CHAR (1)        CONSTRAINT [DF_eSpecialSMS_wStatus] DEFAULT ('A') NOT NULL,
    [wUpdBy]        BIGINT          CONSTRAINT [DF_eSpecialSMS_wUpdBy] DEFAULT ('') NOT NULL,
    [wUpdDt]        DATETIME2 (7)   CONSTRAINT [DF_eSpecialSMS_wUpdDt] DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wCurrDateTime] DATETIME2 (7)   CONSTRAINT [DF_eSpecialSMS_wCurrDateTime] DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    CONSTRAINT [PK__eSpecialSMS] PRIMARY KEY CLUSTERED ([RowID] ASC)
);


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'''A = Active, T = Term', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eSpecialSMS', @level2type = N'COLUMN', @level2name = N'wStatus';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'send date time', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eSpecialSMS', @level2type = N'COLUMN', @level2name = N'wSendDateTime';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'sms message', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eSpecialSMS', @level2type = N'COLUMN', @level2name = N'wMessage';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'agentCodeIn', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eSpecialSMS', @level2type = N'COLUMN', @level2name = N'wAgentCodeIn';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'type in mUsrSMSGroup', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eSpecialSMS', @level2type = N'COLUMN', @level2name = N'wUserType';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'sms send group', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eSpecialSMS', @level2type = N'COLUMN', @level2name = N'wSMSGrp';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'sms type ', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eSpecialSMS', @level2type = N'COLUMN', @level2name = N'wSMSType';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'SMS Date', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eSpecialSMS', @level2type = N'COLUMN', @level2name = N'wDate';


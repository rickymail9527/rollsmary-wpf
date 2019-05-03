CREATE TABLE [dbo].[mCRMAgentSMSSet] (
    [RowID]         BIGINT       NOT NULL,
    [wAgentCodeIn]  VARCHAR (14) NOT NULL,
    [wStatus]       CHAR (1)     NOT NULL,
    [wHasSMS]       CHAR (1)     NOT NULL,
    [wHotel]        CHAR (1)     NOT NULL,
    [wRoomExp]      CHAR (1)     NOT NULL,
    [wRoomKey]      CHAR (1)     NOT NULL,
    [wVehicle]      CHAR (1)     NOT NULL,
    [wShip]         CHAR (1)     NOT NULL,
    [wPlane]        CHAR (1)     NOT NULL,
    [wHelicopter]   CHAR (1)     NOT NULL,
    [wTicket]       CHAR (1)     NOT NULL,
    [wRestaurant]   CHAR (1)     NOT NULL,
    [wCheckIn]      CHAR (1)     NOT NULL,
    [wOtherExp]     CHAR (1)     NOT NULL,
    [wWarmReminder] CHAR (1)     NOT NULL,
    CONSTRAINT [PK_mCRMAgentSMSSet] PRIMARY KEY CLUSTERED ([RowID] ASC)
);




GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'CRM訊息及訂務設定- 温馨提示: ''Y'' - Yes, ''N'' - No', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMAgentSMSSet', @level2type = N'COLUMN', @level2name = N'wWarmReminder';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'CRM訊息及訂務設定- 其他消費: ''Y'' - Yes, ''N'' - No', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMAgentSMSSet', @level2type = N'COLUMN', @level2name = N'wOtherExp';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'CRM訊息及訂務設定- 登機服務: ''Y'' - Yes, ''N'' - No', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMAgentSMSSet', @level2type = N'COLUMN', @level2name = N'wCheckIn';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'CRM訊息及訂務設定- 餐廳: ''Y'' - Yes, ''N'' - No', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMAgentSMSSet', @level2type = N'COLUMN', @level2name = N'wRestaurant';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'CRM訊息及訂務設定- 門票: ''Y'' - Yes, ''N'' - No', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMAgentSMSSet', @level2type = N'COLUMN', @level2name = N'wTicket';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'CRM訊息及訂務設定- 直升機: ''Y'' - Yes, ''N'' - No', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMAgentSMSSet', @level2type = N'COLUMN', @level2name = N'wHelicopter';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'CRM訊息及訂務設定- 飛機票: ''Y'' - Yes, ''N'' - No', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMAgentSMSSet', @level2type = N'COLUMN', @level2name = N'wPlane';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'CRM訊息及訂務設定- 船票: ''Y'' - Yes, ''N'' - No', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMAgentSMSSet', @level2type = N'COLUMN', @level2name = N'wShip';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'CRM訊息及訂務設定- 車務: ''Y'' - Yes, ''N'' - No', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMAgentSMSSet', @level2type = N'COLUMN', @level2name = N'wVehicle';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'CRM訊息及訂務設定- 房間取匙: ''Y'' - Yes, ''N'' - No', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMAgentSMSSet', @level2type = N'COLUMN', @level2name = N'wRoomKey';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'CRM訊息及訂務設定- 房間消費: ''Y'' - Yes, ''N'' - No', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMAgentSMSSet', @level2type = N'COLUMN', @level2name = N'wRoomExp';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'CRM訊息及訂務設定- 酒店/房間: ''Y'' - Yes, ''N'' - No', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMAgentSMSSet', @level2type = N'COLUMN', @level2name = N'wHotel';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'CRM訊息及訂務設定- 停發公司短訊: ''N'' - 停發， ''Y'' - 不停發 (Checking this field && subitems)', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMAgentSMSSet', @level2type = N'COLUMN', @level2name = N'wHasSMS';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'CRM訊息及訂務設定- 暫停訂務: ''S'' - Suspended (暫停),''A'' - Activated(不暫停)', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMAgentSMSSet', @level2type = N'COLUMN', @level2name = N'wStatus';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'CRM訊息及訂務設定- mAgent Table 的RowID', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMAgentSMSSet', @level2type = N'COLUMN', @level2name = N'wAgentCodeIn';


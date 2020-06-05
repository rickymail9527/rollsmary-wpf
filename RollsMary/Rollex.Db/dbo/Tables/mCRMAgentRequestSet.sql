CREATE TABLE [dbo].[mCRMAgentRequestSet] (
    [RowID]                     BIGINT         NOT NULL,
    [wAgentCodeIn]              VARCHAR (14)   NOT NULL,
    [wIsAppointmentAlert]       CHAR (1)       NOT NULL,
    [wIsJoinEventAlert]         CHAR (1)       NOT NULL,
    [wIsDOBAlert]               CHAR (1)       NOT NULL,
    [wIsEntertainmentAlert]     CHAR (1)       NOT NULL,
    [wIsBenefitAlert]           CHAR (1)       NOT NULL,
    [wIsPerformanceRpt]         CHAR (1)       NOT NULL,
    [wIsConsumptionRpt]         CHAR (1)       NOT NULL,
    [wIsRepaymentStatus]        CHAR (1)       NOT NULL,
    [wOther]                    NVARCHAR (100) NOT NULL,
    [wIsDinnerParty]            CHAR (1)       NOT NULL,
    [wIsDinnerPartyByAgent]     CHAR (1)       NOT NULL,
    [wIsDinnerPartyByComp]      CHAR (1)       NOT NULL,
    [wIsGift]                   CHAR (1)       NOT NULL,
    [wIsGiftByAgent]            CHAR (1)       NOT NULL,
    [wIsGiftByComp]             CHAR (1)       NOT NULL,
    [wIsEventInvitation]        CHAR (1)       NOT NULL,
    [wIs24HrsAssistant]         CHAR (1)       NOT NULL,
    [wIsLimoService]            CHAR (1)       NOT NULL,
    [wOtherService]             NVARCHAR (100) NOT NULL,
    [wSpecAgentCodeIn]          VARCHAR (14)   NOT NULL,
    [wIsSpecDinnerParty]        CHAR (1)       NOT NULL,
    [wIsSpecDinnerPartyByAgent] CHAR (1)       NOT NULL,
    [wIsSpecDinnerPartyByComp]  CHAR (1)       NOT NULL,
    [wIsSpecGift]               CHAR (1)       NOT NULL,
    [wIsSpecGiftByAgent]        CHAR (1)       NOT NULL,
    [wIsSpecGiftByComp]         CHAR (1)       NOT NULL,
    [wIsSpecEventInvitation]    CHAR (1)       NOT NULL,
    [wIsSpec24HrsAssistant]     CHAR (1)       NOT NULL,
    [wIsSpecLimoService]        CHAR (1)       NOT NULL,
    [wSpecOther]                NVARCHAR (100) NOT NULL,
    [wIsEmail]                  CHAR (1)       NOT NULL,
    [wIsPhone]                  CHAR (1)       NOT NULL,
    [wIsWeChat]                 CHAR (1)       NOT NULL,
    [wIsSMS]                    CHAR (1)       NOT NULL,
    [wOtherContactMethod]       NVARCHAR (100) NOT NULL,
    [wUpdBy]                    BIGINT         NOT NULL,
    [wUpdDt]                    DATETIME2 (7)  NOT NULL,
    CONSTRAINT [PK_mCRMAgentRequestSet] PRIMARY KEY CLUSTERED ([RowID] ASC)
);




GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'更改時間', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMAgentRequestSet', @level2type = N'COLUMN', @level2name = N'wUpdDt';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'更改人', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMAgentRequestSet', @level2type = N'COLUMN', @level2name = N'wUpdBy';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'以其他方式通知', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMAgentRequestSet', @level2type = N'COLUMN', @level2name = N'wOtherContactMethod';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'以短信通知', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMAgentRequestSet', @level2type = N'COLUMN', @level2name = N'wIsSMS';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'以微信通知', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMAgentRequestSet', @level2type = N'COLUMN', @level2name = N'wIsWeChat';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'以電話通知', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMAgentRequestSet', @level2type = N'COLUMN', @level2name = N'wIsPhone';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'以電郵通知', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMAgentRequestSet', @level2type = N'COLUMN', @level2name = N'wIsEmail';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'其他(特別戶口)服務', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMAgentRequestSet', @level2type = N'COLUMN', @level2name = N'wSpecOther';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'勞斯萊斯接送服務(特別戶口)', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMAgentRequestSet', @level2type = N'COLUMN', @level2name = N'wIsSpecLimoService';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'24 小時助理團隊(特別戶口)（卓越以上客戶）', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMAgentRequestSet', @level2type = N'COLUMN', @level2name = N'wIsSpec24HrsAssistant';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'活動邀請 (特別戶口)', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMAgentRequestSet', @level2type = N'COLUMN', @level2name = N'wIsSpecEventInvitation';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'安排生日飯局及生日禮物(特別戶口) - 公司名義', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMAgentRequestSet', @level2type = N'COLUMN', @level2name = N'wIsSpecGiftByComp';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'安排生日飯局及生日禮物(特別戶口) -您的名義', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMAgentRequestSet', @level2type = N'COLUMN', @level2name = N'wIsSpecGiftByAgent';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'安排生日飯局及生日禮物(特別戶口)', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMAgentRequestSet', @level2type = N'COLUMN', @level2name = N'wIsSpecGift';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'安排生日飯局及生日禮物(特別戶口) - 公司名義', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMAgentRequestSet', @level2type = N'COLUMN', @level2name = N'wIsSpecDinnerPartyByComp';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'安排生日飯局及生日禮物 (特別戶口)- 您的名義', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMAgentRequestSet', @level2type = N'COLUMN', @level2name = N'wIsSpecDinnerPartyByAgent';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'安排生日飯局及生日禮物(特別戶口)', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMAgentRequestSet', @level2type = N'COLUMN', @level2name = N'wIsSpecDinnerParty';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'特別戶口', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMAgentRequestSet', @level2type = N'COLUMN', @level2name = N'wSpecAgentCodeIn';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'其他服務', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMAgentRequestSet', @level2type = N'COLUMN', @level2name = N'wOtherService';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'勞斯萊斯接送服務', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMAgentRequestSet', @level2type = N'COLUMN', @level2name = N'wIsLimoService';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'24 小時助理團隊（卓越以上客戶）', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMAgentRequestSet', @level2type = N'COLUMN', @level2name = N'wIs24HrsAssistant';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'活動邀請 ', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMAgentRequestSet', @level2type = N'COLUMN', @level2name = N'wIsEventInvitation';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'安排生日飯局及生日禮物 - 公司名義', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMAgentRequestSet', @level2type = N'COLUMN', @level2name = N'wIsGiftByComp';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'安排生日飯局及生日禮物 -您的名義', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMAgentRequestSet', @level2type = N'COLUMN', @level2name = N'wIsGiftByAgent';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'安排生日飯局及生日禮物', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMAgentRequestSet', @level2type = N'COLUMN', @level2name = N'wIsGift';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'安排生日飯局及生日禮物 - 公司名義', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMAgentRequestSet', @level2type = N'COLUMN', @level2name = N'wIsDinnerPartyByComp';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'安排生日飯局及生日禮物 - 您的名義', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMAgentRequestSet', @level2type = N'COLUMN', @level2name = N'wIsDinnerPartyByAgent';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'安排生日飯局及生日禮物', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMAgentRequestSet', @level2type = N'COLUMN', @level2name = N'wIsDinnerParty';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'其他', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMAgentRequestSet', @level2type = N'COLUMN', @level2name = N'wOther';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'提供下線之還款狀況', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMAgentRequestSet', @level2type = N'COLUMN', @level2name = N'wIsRepaymentStatus';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'提供下線之消費報表', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMAgentRequestSet', @level2type = N'COLUMN', @level2name = N'wIsConsumptionRpt';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'提供下線之業績報表', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMAgentRequestSet', @level2type = N'COLUMN', @level2name = N'wIsPerformanceRpt';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'提示下線所獲得之禮遇', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMAgentRequestSet', @level2type = N'COLUMN', @level2name = N'wIsBenefitAlert';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'提示下線將獲邀之應酬 ', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMAgentRequestSet', @level2type = N'COLUMN', @level2name = N'wIsEntertainmentAlert';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'提示下線生日', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMAgentRequestSet', @level2type = N'COLUMN', @level2name = N'wIsDOBAlert';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'提示下線所參加之活動', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMAgentRequestSet', @level2type = N'COLUMN', @level2name = N'wIsJoinEventAlert';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'提示下線之要求約見老闆', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMAgentRequestSet', @level2type = N'COLUMN', @level2name = N'wIsAppointmentAlert';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'下線代理', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMAgentRequestSet', @level2type = N'COLUMN', @level2name = N'wAgentCodeIn';


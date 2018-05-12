CREATE TABLE [dbo].[mCRMAgentMembershipInfo] (
    [RowID]                 BIGINT        NOT NULL,
    [wAgentCodeIn]          VARCHAR (14)  NOT NULL,
    [wAutoPayAuthLetter]    CHAR (1)      NOT NULL,
    [wDownloadSunCityApp]   CHAR (1)      NOT NULL,
    [wSubscribeSunCity]     CHAR (1)      NOT NULL,
    [wIntroSunChat]         CHAR (1)      NOT NULL,
    [wDoNotDistrubList]     CHAR (1)      NOT NULL,
    [wMemberCard]           NVARCHAR (30) CONSTRAINT [DF_mCRMAgentMembershipInfo_wMemberCard] DEFAULT ('') NOT NULL,
    [wCardValidFrom]        DATETIME2 (7) NULL,
    [wFirstChoiceMessage]   VARCHAR (36)  NOT NULL,
    [wMembershipClubRemark] VARCHAR (300) NOT NULL,
    [wStatus]               CHAR (1)      NOT NULL,
    [wUpdBy]                BIGINT        NOT NULL,
    [wUpdDt]                DATETIME2 (7) NOT NULL,
    CONSTRAINT [PK_mCRMAgentMembershipInfo] PRIMARY KEY CLUSTERED ([RowID] ASC)
);








GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N' CRM戶口會藉部相關資料管理 - 會藉部備註', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMAgentMembershipInfo', @level2type = N'COLUMN', @level2name = N'wMembershipClubRemark';




GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'CRM戶口會藉部相關資料管理 - 首選收訊息方式 wCode from mCRMLookUp where wType=''MESSAGEMETHOD'' ', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMAgentMembershipInfo', @level2type = N'COLUMN', @level2name = N'wFirstChoiceMessage';




GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'CRM戶口會藉部相關資料管理 - 更改日期', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMAgentMembershipInfo', @level2type = N'COLUMN', @level2name = N'wUpdDt';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'CRM戶口會藉部相關資料管理 - 經手人', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMAgentMembershipInfo', @level2type = N'COLUMN', @level2name = N'wUpdBy';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'CRM戶口會藉部相關資料管理 - 關注太陽城訂閱號: [Y]es or [N]o', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMAgentMembershipInfo', @level2type = N'COLUMN', @level2name = N'wSubscribeSunCity';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'CRM戶口會藉部相關資料管理 - 狀態: [A]ctivated or [T]erminated', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMAgentMembershipInfo', @level2type = N'COLUMN', @level2name = N'wStatus';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'CRM戶口會藉部相關資料管理 - 會員卡', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMAgentMembershipInfo', @level2type = N'COLUMN', @level2name = N'wMemberCard';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'CRM戶口會藉部相關資料管理 - 介紹SUN CHAT: [Y]es or [N]o', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMAgentMembershipInfo', @level2type = N'COLUMN', @level2name = N'wIntroSunChat';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'CRM戶口會藉部相關資料管理 - 下載太陽城APP: [Y]es or [N]o', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMAgentMembershipInfo', @level2type = N'COLUMN', @level2name = N'wDownloadSunCityApp';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'CRM戶口會藉部相關資料管理 - 不打擾名單: [Y]es or [N]o', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMAgentMembershipInfo', @level2type = N'COLUMN', @level2name = N'wDoNotDistrubList';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'CRM戶口會藉部相關資料管理 - 換卡日期', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMAgentMembershipInfo', @level2type = N'COLUMN', @level2name = N'wCardValidFrom';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'CRM戶口會藉部相關資料管理 - 自動轉帳授權書: [Y]es or [N]o', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMAgentMembershipInfo', @level2type = N'COLUMN', @level2name = N'wAutoPayAuthLetter';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'CRM戶口會藉部相關資料管理 - wAgentCodeIn mAgent', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMAgentMembershipInfo', @level2type = N'COLUMN', @level2name = N'wAgentCodeIn';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'CRM戶口會藉部相關資料管理 - RowID', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMAgentMembershipInfo', @level2type = N'COLUMN', @level2name = N'RowID';


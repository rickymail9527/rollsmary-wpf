CREATE TABLE [dbo].[mCRMShop] (
    [RowID]        BIGINT         NOT NULL,
    [wType]        VARCHAR (15)   NOT NULL,
    [wCName]       NVARCHAR (100) NOT NULL,
    [wEName]       VARCHAR (100)  NOT NULL,
    [wHotelRID]    BIGINT         NOT NULL,
    [wCountryCode] VARCHAR (3)    NOT NULL,
    [wAddress]     NVARCHAR (200) NOT NULL,
    [wStyleRID]    BIGINT         NOT NULL,
    [wClass]       VARCHAR (10)   NOT NULL,
    [wOpenHour]    NVARCHAR (50)  NOT NULL,
    [wMenu]        NVARCHAR (500) NOT NULL,
    [wSeat]        NVARCHAR (100) NOT NULL,
    [wIsCreditPay] CHAR (1)       NOT NULL,
    [wIsBTM]       CHAR (1)       NOT NULL,
    [wTel]         NVARCHAR (50)  NOT NULL,
    [wMinCharge]   NVARCHAR (50)  NOT NULL,
    [wCreateBy]    BIGINT         NOT NULL,
    [wRemark]      NVARCHAR (500) NOT NULL,
    [wStatus]      CHAR (1)       NOT NULL,
    [wLineGrp]     NVARCHAR (10)  NOT NULL,
    [wUpdBy]       BIGINT         NOT NULL,
    [wUpdDt]       DATETIME2 (7)  NOT NULL,
    CONSTRAINT [PK_mCRMShop] PRIMARY KEY CLUSTERED ([RowID] ASC)
);




GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'負責人 (用登入個User Code In)', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMShop', @level2type = N'COLUMN', @level2name = N'wCreateBy';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'最低消費', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMShop', @level2type = N'COLUMN', @level2name = N'wMinCharge';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'BTM  是否可用 (Member Card)', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMShop', @level2type = N'COLUMN', @level2name = N'wIsBTM';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'簽單(option set : 是/否)', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMShop', @level2type = N'COLUMN', @level2name = N'wIsCreditPay';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'坐位數', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMShop', @level2type = N'COLUMN', @level2name = N'wSeat';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'菜單', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMShop', @level2type = N'COLUMN', @level2name = N'wMenu';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'營業時間', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMShop', @level2type = N'COLUMN', @level2name = N'wOpenHour';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'豪華級/第一級/第二級', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMShop', @level2type = N'COLUMN', @level2name = N'wClass';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'菜式  (用菜式資料的dropdown)', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMShop', @level2type = N'COLUMN', @level2name = N'wStyleRID';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'Restaurant 餐廳/SPA ', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMShop', @level2type = N'COLUMN', @level2name = N'wType';


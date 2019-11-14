CREATE TABLE [dbo].[mCRMCounter] (
    [RowID]        BIGINT         NOT NULL,
    [wLineGrp]     NVARCHAR (10)  NOT NULL,
    [wCompNo]      INT            NOT NULL,
    [wName]        NVARCHAR (30)  NOT NULL,
    [wRoomID]      INT            NOT NULL,
    [wCountryCode] CHAR (3)       NOT NULL,
    [wHotelRID]    BIGINT         NOT NULL,
    [wCurrCode]    VARCHAR (3)    NOT NULL,
    [wRemark]      NVARCHAR (500) NOT NULL,
    [wSearchKey]   NVARCHAR (20)  NOT NULL,
    [wStatus]      CHAR (1)       NOT NULL,
    [wUpdBy]       BIGINT         NOT NULL,
    [wUpdDt]       DATETIME2 (7)  NOT NULL,
    CONSTRAINT [PK_mCRMCounter] PRIMARY KEY CLUSTERED ([RowID] ASC)
);








GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'工作場所: ''A''ctivated=使用中, ''S''uspended=已停用 ', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMCounter', @level2type = N'COLUMN', @level2name = N'wStatus';






GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'工作場所: 尋找字眼', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMCounter', @level2type = N'COLUMN', @level2name = N'wSearchKey';




GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'工作場所: 備註', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMCounter', @level2type = N'COLUMN', @level2name = N'wRemark';




GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'工作場所: 使用貨幣', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMCounter', @level2type = N'COLUMN', @level2name = N'wCurrCode';




GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'工作場所: 預設酒店', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMCounter', @level2type = N'COLUMN', @level2name = N'wHotelRID';




GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'工作場所: 地區', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMCounter', @level2type = N'COLUMN', @level2name = N'wCountryCode';




GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'工作場所: SMS ''s Room ID', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMCounter', @level2type = N'COLUMN', @level2name = N'wRoomID';




GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'工作場所: 場管名稱', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMCounter', @level2type = N'COLUMN', @level2name = N'wName';




GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'工作場所: 是Under 邊個 mCompany.wCompNo 管理 (可以是冇聯系)', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMCounter', @level2type = N'COLUMN', @level2name = N'wCompNo';




GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'工作場所: wUpdDt ', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMCounter', @level2type = N'COLUMN', @level2name = N'wUpdDt';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'工作場所: 經手人 wUpdBy', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMCounter', @level2type = N'COLUMN', @level2name = N'wUpdBy';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'工作場所 wLineGrp', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMCounter', @level2type = N'COLUMN', @level2name = N'wLineGrp';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'工作場所 RowID', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMCounter', @level2type = N'COLUMN', @level2name = N'RowID';


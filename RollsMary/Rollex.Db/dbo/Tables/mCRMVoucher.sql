CREATE TABLE [dbo].[mCRMVoucher] (
    [RowID]            BIGINT          NOT NULL,
    [wCounterRID]      BIGINT          NOT NULL,
    [wCorporateRID]    BIGINT          NOT NULL,
    [wVoucherRefNo]    BIGINT          NOT NULL,
    [wVoucherType]     NVARCHAR (50)   CONSTRAINT [DF_mCRMVoucher_wVoucherType] DEFAULT ('') NOT NULL,
    [wVoucherValue]    DECIMAL (18, 4) NOT NULL,
    [wVoucherCurrCode] VARCHAR (3)     NOT NULL,
    [wRemark]          NVARCHAR (300)  CONSTRAINT [DF_mCRMVoucher_wRemark] DEFAULT ('') NOT NULL,
    [wStatus]          CHAR (1)        CONSTRAINT [DF_mCRMVoucher_wStatus] DEFAULT ('A') NOT NULL,
    [wUpdBy]           BIGINT          NOT NULL,
    [wUpdDt]           DATETIME2 (7)   CONSTRAINT [DF_mCRMVoucher_wUpdDt] DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    CONSTRAINT [PK_mCRMVoucher] PRIMARY KEY CLUSTERED ([RowID] ASC)
);


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'消費券記錄管理 - 經手時間', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMVoucher', @level2type = N'COLUMN', @level2name = N'wUpdDt';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'消費券記錄管理 - 經手人', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMVoucher', @level2type = N'COLUMN', @level2name = N'wUpdBy';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'消費券記錄管理 - 狀態原因', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMVoucher', @level2type = N'COLUMN', @level2name = N'wStatus';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'消費券記錄管理 - 備註', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMVoucher', @level2type = N'COLUMN', @level2name = N'wRemark';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'消費券記錄管理 - 消費券票值(貨幣)', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMVoucher', @level2type = N'COLUMN', @level2name = N'wVoucherCurrCode';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'消費券記錄管理 - 消費券票值', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMVoucher', @level2type = N'COLUMN', @level2name = N'wVoucherValue';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'消費券記錄管理 - 消費券種類', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMVoucher', @level2type = N'COLUMN', @level2name = N'wVoucherType';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'消費券記錄管理 - 消費券編號', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMVoucher', @level2type = N'COLUMN', @level2name = N'wVoucherRefNo';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'消費券記錄管理 - 廳團(SELECT RowID FROM dbo.mCRMLookUp AS mclu WHERE wType = ''CORPORATE'' AND mclu.wActive = ''Y'')', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMVoucher', @level2type = N'COLUMN', @level2name = N'wCorporateRID';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'消費券記錄管理 - 出票場館(Select RowID from mCRMCounter where wStatus = ''A'')', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMVoucher', @level2type = N'COLUMN', @level2name = N'wCounterRID';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'消費券記錄管理 - RowID (Primary Key)', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMVoucher', @level2type = N'COLUMN', @level2name = N'RowID';


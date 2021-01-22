CREATE TABLE [dbo].[mCRMAuthCustPassport] (
    [RowID]             BIGINT         NOT NULL,
    [wAgentCodeIn]      VARCHAR (14)   NOT NULL,
    [wAuthCustRID]      BIGINT         NOT NULL,
    [wPassportTypeCode] VARCHAR (36)   NOT NULL,
    [wENamePinYin]      VARCHAR (50)   CONSTRAINT [DF_mCRMAuthCustPassport_wENamePinYin] DEFAULT ('') NOT NULL,
    [wDateOfBirth]      DATETIME2 (7)  NULL,
    [wPassportNo]       VARCHAR (100)  NOT NULL,
    [wIssuedPlace]      NVARCHAR (200) CONSTRAINT [DF_mCRMAuthCustPassport_wIssuedPlace] DEFAULT ('') NOT NULL,
    [wValidUntil]       DATETIME2 (7)  CONSTRAINT [DF_mCRMAuthCustPassport_wValidUntil] DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wRemark]           NVARCHAR (300) CONSTRAINT [DF_mCRMAuthCustPassport_wRemark] DEFAULT ('') NOT NULL,
    [wStatus]           CHAR (1)       CONSTRAINT [DF_mCRMAuthCustPassport_wStatus] DEFAULT ('A') NOT NULL,
    [wUpdBy]            BIGINT         CONSTRAINT [DF_mCRMAuthCustPassport_wUpdBy] DEFAULT ((0)) NOT NULL,
    [wUpdDt]            DATETIME2 (7)  CONSTRAINT [DF_mCRMAuthCustPassport_wUpdDt] DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    CONSTRAINT [PK_mCRMAuthCustPassport] PRIMARY KEY CLUSTERED ([RowID] ASC)
);


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'客人/授權人等旅遊証件記錄 - 更新日期', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMAuthCustPassport', @level2type = N'COLUMN', @level2name = N'wUpdDt';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'客人/授權人等旅遊証件記錄 - 負責人(wUpdBy bigint)', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMAuthCustPassport', @level2type = N'COLUMN', @level2name = N'wUpdBy';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'客人/授權人等旅遊証件記錄 - 狀態原因', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMAuthCustPassport', @level2type = N'COLUMN', @level2name = N'wStatus';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'客人/授權人等旅遊証件記錄 - 備註(nvarchar(300))', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMAuthCustPassport', @level2type = N'COLUMN', @level2name = N'wRemark';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'客人/授權人等旅遊証件記錄 - 有效期至 (Datetime2(7) not null default dbo.fnUTC8Now())', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMAuthCustPassport', @level2type = N'COLUMN', @level2name = N'wValidUntil';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'客人/授權人等旅遊証件記錄 - 簽發地 (SELECT wProvince FROM dbo.mCRMPassportIssuedCountry WHERE wStatus = ''A'')', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMAuthCustPassport', @level2type = N'COLUMN', @level2name = N'wIssuedPlace';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'客人/授權人等旅遊証件記錄 - 證件號碼', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMAuthCustPassport', @level2type = N'COLUMN', @level2name = N'wPassportNo';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'客人/授權人等旅遊証件記錄 - 出生日期', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMAuthCustPassport', @level2type = N'COLUMN', @level2name = N'wDateOfBirth';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'客人/授權人等旅遊証件記錄 - 英文名字拼音 (varchar(14))', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMAuthCustPassport', @level2type = N'COLUMN', @level2name = N'wENamePinYin';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'客人/授權人等旅遊証件記錄 -  證件類別  SELECT wCode FROM dbo.mCRMLookUp WHERE wtype = ''PASSPORTTYPE'' AND wActive=''Y''', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMAuthCustPassport', @level2type = N'COLUMN', @level2name = N'wPassportTypeCode';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'客人/授權人等旅遊証件記錄 - wAuthCustRID (RowID from mCustomer/mAgent where wType = ''AUTH'') 客人', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMAuthCustPassport', @level2type = N'COLUMN', @level2name = N'wAuthCustRID';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'客人/授權人等旅遊証件記錄 - wAgentCodeIn (客人) mCustomer', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMAuthCustPassport', @level2type = N'COLUMN', @level2name = N'wAgentCodeIn';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'客人/授權人等旅遊証件記錄管理 - RowID', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMAuthCustPassport', @level2type = N'COLUMN', @level2name = N'RowID';


CREATE TABLE [dbo].[mCRMCounterDtl] (
    [RowID]          BIGINT         NOT NULL,
    [wCounterRID]    BIGINT         NOT NULL,
    [wDepartmentRID] BIGINT         NOT NULL,
    [wContactMethod] INT            NOT NULL,
    [wContact]       NVARCHAR (200) NOT NULL,
    [wSMSType]       VARCHAR (20)   NOT NULL,
    [wCName]         NVARCHAR (30)  NOT NULL,
    [wEName]         NVARCHAR (30)  NOT NULL,
    [wJapanName]     NVARCHAR (30)  NOT NULL,
    [wKoreaName]     NVARCHAR (30)  NOT NULL,
    [wThaiName]      NVARCHAR (30)  NOT NULL,
    [wStatus]        CHAR (1)       NOT NULL,
    [wUpdBy]         BIGINT         NOT NULL,
    [wUpdDt]         DATETIME2 (7)  NOT NULL,
    CONSTRAINT [PK_mCRMCounterDtl] PRIMARY KEY CLUSTERED ([RowID] ASC)
);






GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'A=使用中, S=已停用 ', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMCounterDtl', @level2type = N'COLUMN', @level2name = N'wStatus';




GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'名稱(泰)', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMCounterDtl', @level2type = N'COLUMN', @level2name = N'wThaiName';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'名稱(韓)', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMCounterDtl', @level2type = N'COLUMN', @level2name = N'wKoreaName';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'名稱(日)', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMCounterDtl', @level2type = N'COLUMN', @level2name = N'wJapanName';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'名稱(英)', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMCounterDtl', @level2type = N'COLUMN', @level2name = N'wEName';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'名稱(中)', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMCounterDtl', @level2type = N'COLUMN', @level2name = N'wCName';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'Push SMS/SMS', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMCounterDtl', @level2type = N'COLUMN', @level2name = N'wSMSType';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'電話號碼/電郵', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMCounterDtl', @level2type = N'COLUMN', @level2name = N'wContact';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'聯絡類型', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMCounterDtl', @level2type = N'COLUMN', @level2name = N'wContactMethod';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'部門', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMCounterDtl', @level2type = N'COLUMN', @level2name = N'wDepartmentRID';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'場館 ID', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMCounterDtl', @level2type = N'COLUMN', @level2name = N'wCounterRID';


CREATE TABLE [dbo].[mCRMPassportIssuedCountry] (
    [RowID]           BIGINT         NOT NULL,
    [wCountryCode]    CHAR (3)       NOT NULL,
    [wSort]           INT            NOT NULL,
    [wPersonInCharge] BIGINT         NOT NULL,
    [wLineGrp]        CHAR (1)       NOT NULL,
    [wProvince]       NVARCHAR (200) NOT NULL,
    [wStatus]         CHAR (1)       NOT NULL,
    [wUpdBy]          BIGINT         NOT NULL,
    [wUpdDt]          DATETIME2 (7)  NOT NULL,
    CONSTRAINT [PK_mCRMPassportIssuedCountry] PRIMARY KEY CLUSTERED ([RowID] ASC)
);










GO



GO



GO



GO



GO



GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'證件簽發地: wSort', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMPassportIssuedCountry', @level2type = N'COLUMN', @level2name = N'wSort';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'證件簽發地: wPersonInCharge', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMPassportIssuedCountry', @level2type = N'COLUMN', @level2name = N'wPersonInCharge';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'證件簽發地: wCountryCode', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMPassportIssuedCountry', @level2type = N'COLUMN', @level2name = N'wCountryCode';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'證件簽發地: RowID', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMPassportIssuedCountry', @level2type = N'COLUMN', @level2name = N'RowID';


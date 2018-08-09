CREATE TABLE [dbo].[mCRMGiftDtl] (
    [RowID]    BIGINT         NOT NULL,
    [wGiftRID] BIGINT         NOT NULL,
    [wName]    NVARCHAR (100) NOT NULL,
    [wStatus]  CHAR (1)       NOT NULL,
    [wLineGrp] NVARCHAR (10)  NOT NULL,
    [wUpdBy]   BIGINT         NOT NULL,
    [wUpdDt]   DATETIME2 (7)  NOT NULL,
    CONSTRAINT [PK_mGiftDtlCRM] PRIMARY KEY CLUSTERED ([RowID] ASC)
);








GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'A=使用中, S=已停用 ', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMGiftDtl', @level2type = N'COLUMN', @level2name = N'wStatus';




GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'送禮/特批副類型內容 (if相同名稱, Warming ONLY that can allow to pass)', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMGiftDtl', @level2type = N'COLUMN', @level2name = N'wName';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'送贈ID', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMGiftDtl', @level2type = N'COLUMN', @level2name = N'wGiftRID';


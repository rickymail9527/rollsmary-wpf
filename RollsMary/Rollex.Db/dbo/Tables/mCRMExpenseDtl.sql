CREATE TABLE [dbo].[mCRMExpenseDtl] (
    [RowID]       BIGINT         NOT NULL,
    [wExpRID]     BIGINT         NOT NULL,
    [wName]       NVARCHAR (100) NOT NULL,
    [wGiftRID]    BIGINT         NOT NULL,
    [wGiftDtlRID] BIGINT         NOT NULL,
    [wSearchKey]  NVARCHAR (20)  NOT NULL,
    [wStatus]     CHAR (1)       NOT NULL,
    [wLineGrp]    NVARCHAR (10)  NOT NULL,
    [wUpdBy]      BIGINT         NOT NULL,
    [wUpdDt]      DATETIME2 (7)  NOT NULL,
    CONSTRAINT [PK_mCRMExpenseDtl] PRIMARY KEY CLUSTERED ([RowID] ASC)
);








GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'A=使用中, S=已停用 ', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMExpenseDtl', @level2type = N'COLUMN', @level2name = N'wStatus';




GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'尋找字眼', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMExpenseDtl', @level2type = N'COLUMN', @level2name = N'wSearchKey';


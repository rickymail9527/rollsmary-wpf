CREATE TABLE [dbo].[eDocument] (
    [RowID]       BIGINT         NOT NULL,
    [wCompNo]     INT            NOT NULL,
    [wCageCodeIn] VARCHAR (14)   NOT NULL,
    [wRefTable]   VARCHAR (50)   NOT NULL,
    [wRefRID]     BIGINT         NOT NULL,
    [wDocName]    NVARCHAR (100) NULL,
    [wDocExt]     VARCHAR (5)    NULL,
    [wType]       VARCHAR (20)   NULL,
    [wCategory]   VARCHAR (20)   NULL,
    [wDesc]       NVARCHAR (100) NULL,
    [wStatus]     CHAR (1)       DEFAULT ('A') NOT NULL,
    [wUpdBy]      BIGINT         NULL,
    [wUpdDt]      DATETIME2 (7)  CONSTRAINT [DF__eDocument__wUpdD__38141EDA] DEFAULT ([dbo].[fnUTC8Now]()) NULL,
    PRIMARY KEY CLUSTERED ([RowID] ASC)
);










GO



GO



GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'VISA/PASSPORT/SIGNATURE/APPFORM/DOC', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eDocument', @level2type = N'COLUMN', @level2name = N'wType';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'mAgent/mCustomer/eOperateTranDtl/eBPlayDtl', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eDocument', @level2type = N'COLUMN', @level2name = N'wRefTable';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'PHOTO/DOC', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eDocument', @level2type = N'COLUMN', @level2name = N'wCategory';


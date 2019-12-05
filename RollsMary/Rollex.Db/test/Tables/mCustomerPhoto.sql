CREATE TABLE [test].[mCustomerPhoto] (
    [RowID]       BIGINT          NOT NULL,
    [wRefRid]     BIGINT          NOT NULL,
    [wPhoto]      VARBINARY (MAX) NULL,
    [wIDCopy]     VARBINARY (MAX) NULL,
    [wPassport]   VARBINARY (MAX) NULL,
    [wAppForm]    VARBINARY (MAX) NULL,
    [wUpdBy]      BIGINT          NULL,
    [wUpdDt]      DATETIME        NULL,
    [wPhotoDt]    DATETIME2 (6)   NULL,
    [wIDCopyDt]   DATETIME2 (6)   NULL,
    [wPassportDt] DATETIME2 (6)   NULL,
    [wAppFormDt]  DATETIME2 (6)   NULL,
    PRIMARY KEY CLUSTERED ([RowID] ASC)
);








GO



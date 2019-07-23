CREATE TABLE [test].[mAgentPhoto_caga] (
    [RowID]        BIGINT          NOT NULL,
    [wCompNo]      INT             NOT NULL,
    [wCageCodeIn]  NVARCHAR (10)   NOT NULL,
    [wAgentCodeIn] NVARCHAR (18)   NOT NULL,
    [wPhoto]       VARBINARY (MAX) NULL,
    [wIDCopy]      VARBINARY (MAX) NULL,
    [wPassport]    VARBINARY (MAX) NULL,
    [wAppForm]     VARBINARY (MAX) NULL,
    [wSignature]   VARBINARY (MAX) NULL,
    [wUpdBy]       BIGINT          NULL,
    [wUpdDt]       DATETIME        NULL,
    [wPhotoDt]     DATETIME2 (6)   NULL,
    [wIDCopyDt]    DATETIME2 (6)   NULL,
    [wPassportDt]  DATETIME2 (6)   NULL,
    [wAppFormDt]   DATETIME2 (6)   NULL,
    [wSignatureDt] DATETIME2 (6)   NULL
);


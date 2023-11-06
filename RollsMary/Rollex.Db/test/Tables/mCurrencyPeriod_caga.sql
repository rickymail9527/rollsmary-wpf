CREATE TABLE [test].[mCurrencyPeriod_caga] (
    [RowID]         BIGINT          NOT NULL,
    [wCompNo]       INT             NOT NULL,
    [wCageCodeIn]   NVARCHAR (10)   NOT NULL,
    [wCurrCode]     NVARCHAR (5)    NOT NULL,
    [wPeriodCodeIn] NVARCHAR (20)   NULL,
    [wFxRate]       NUMERIC (18, 4) NULL,
    [wFxRateDivide] NUMERIC (18, 4) NULL,
    [wToCurrCode]   NVARCHAR (5)    NULL,
    [wYearMth]      NVARCHAR (6)    NULL,
    [wUpdBy]        BIGINT          NULL,
    [wUpdDt]        DATETIME        NULL
);


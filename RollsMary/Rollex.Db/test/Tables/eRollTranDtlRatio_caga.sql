CREATE TABLE [test].[eRollTranDtlRatio_caga] (
    [RowID]         BIGINT          NOT NULL,
    [wReferRID]     BIGINT          NOT NULL,
    [wRollTypeCode] NVARCHAR (10)   NOT NULL,
    [wRollInput]    NUMERIC (18, 4) NULL,
    [wRollRatio]    NUMERIC (18, 4) NULL,
    [wRatio]        NUMERIC (18, 4) NULL,
    [wUpdBy]        BIGINT          NULL,
    [wUpdDt]        DATETIME        NULL
);


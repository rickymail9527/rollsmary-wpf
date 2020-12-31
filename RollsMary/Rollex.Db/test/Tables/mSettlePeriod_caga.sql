CREATE TABLE [test].[mSettlePeriod_caga] (
    [RowID]          BIGINT        NOT NULL,
    [wCompNo]        INT           NOT NULL,
    [wPeriodCodeIn]  NVARCHAR (20) NOT NULL,
    [wYear]          NVARCHAR (4)  NOT NULL,
    [wMonth]         NVARCHAR (2)  NOT NULL,
    [wPeriod]        NVARCHAR (2)  NOT NULL,
    [wStartDate]     DATETIME      NOT NULL,
    [wEndDate]       DATETIME      NOT NULL,
    [wStartDateTime] DATETIME      NULL,
    [wEndDateTime]   DATETIME      NULL,
    [wUpdBy]         BIGINT        NOT NULL,
    [wUpdDt]         DATETIME      NOT NULL
);


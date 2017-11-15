CREATE TABLE [dbo].[ePointsTrading] (
    [RowID]                BIGINT          NOT NULL,
    [wRequestDt]           DATETIME2 (7)   NOT NULL,
    [wTargetExpiryDate]    DATE            NOT NULL,
    [wTargetAmt]           NUMERIC (18, 4) NOT NULL,
    [wTargetDiscountRatio] NUMERIC (18, 4) NOT NULL,
    [wAmtDone]             NUMERIC (18, 4) NOT NULL,
    [wAgentCodeIn]         VARCHAR (14)    NOT NULL,
    [wPointsType]          VARCHAR (30)    NOT NULL,
    [wTradingType]         VARCHAR (30)    NOT NULL,
    [wTradingStatus]       VARCHAR (30)    NOT NULL,
    [wStatus]              CHAR (1)        NOT NULL,
    [wCrtDt]               DATETIME2 (7)   NOT NULL,
    [wCrtBy]               BIGINT          NOT NULL,
    [wUpdDt]               DATETIME2 (7)   NOT NULL,
    [wUpdBy]               BIGINT          NOT NULL,
    CONSTRAINT [PK_ePointsTradingTran] PRIMARY KEY CLUSTERED ([RowID] ASC)
);


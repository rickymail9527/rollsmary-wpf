CREATE TABLE [test].[eIOUPenaltyAgentDtlTran] (
    [RowID]             BIGINT          NOT NULL,
    [wPenaltyRID]       BIGINT          NOT NULL,
    [wPenaltyDtlRID]    BIGINT          NOT NULL,
    [wPenaltySettleRID] BIGINT          NULL,
    [wAgentCodeIn]      VARCHAR (14)    NOT NULL,
    [wCurDateTime]      DATETIME2 (7)   NOT NULL,
    [wFreezeRate]       NUMERIC (12, 6) DEFAULT ((1)) NOT NULL,
    [wCurrCode]         VARCHAR (3)     NOT NULL,
    [wFxRate]           NUMERIC (12, 6) DEFAULT ((1)) NOT NULL,
    [wAmount]           NUMERIC (18, 4) DEFAULT ((0)) NOT NULL,
    [wAmountHKD]        NUMERIC (18, 4) DEFAULT ((0)) NOT NULL,
    [wType]             VARCHAR (3)     DEFAULT ('') NOT NULL,
    [wStatus]           CHAR (1)        NOT NULL,
    [wTotSettleAmt]     NUMERIC (18, 4) DEFAULT ((0)) NOT NULL,
    [wTotSettleAmtHKD]  NUMERIC (18, 4) DEFAULT ((0)) NOT NULL,
    [wUpdBy]            BIGINT          NOT NULL,
    [wUpdDt]            DATETIME2 (7)   NOT NULL,
    CONSTRAINT [PK_eIOUPenaltyAgentDtlTran] PRIMARY KEY CLUSTERED ([RowID] ASC)
);


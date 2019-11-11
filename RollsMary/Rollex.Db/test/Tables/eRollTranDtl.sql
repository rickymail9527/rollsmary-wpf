CREATE TABLE [test].[eRollTranDtl] (
    [RowID]                BIGINT          NOT NULL,
    [wCompNo]              INT             DEFAULT ((0)) NOT NULL,
    [wCageCodeIn]          VARCHAR (14)    DEFAULT ('') NOT NULL,
    [wTranNo]              VARCHAR (14)    DEFAULT ('') NOT NULL,
    [wSeqNo]               INT             DEFAULT ((1)) NOT NULL,
    [wDate]                DATE            NULL,
    [wShift]               CHAR (1)        DEFAULT ('') NOT NULL,
    [wPeriodCodeIn]        VARCHAR (14)    NULL,
    [wRollDateTime]        DATETIME2 (7)   NOT NULL,
    [wCashType]            VARCHAR (5)     DEFAULT ('') NOT NULL,
    [wRolling]             NUMERIC (22, 4) NOT NULL,
    [wDailyBal]            NUMERIC (22, 4) NOT NULL,
    [wMthBal]              NUMERIC (22, 4) NOT NULL,
    [wRemark]              NVARCHAR (100)  DEFAULT ('') NULL,
    [wSetType]             VARCHAR (5)     NULL,
    [wUpdBy]               BIGINT          NULL,
    [wUpdDt]               DATETIME2 (7)   DEFAULT ([dbo].[fnUTC8Now]()) NULL,
    [wPrtPage]             INT             NULL,
    [wPrtRow]              INT             NULL,
    [wRollTranBal]         NUMERIC (22, 4) NULL,
    [wIOURefNo]            VARCHAR (50)    NULL,
    [wSettleInstantTranNo] VARCHAR (20)    NULL,
    [wYear]                CHAR (4)        NULL,
    [wMonth]               CHAR (2)        NULL,
    [wAgentCodeIn]         VARCHAR (14)    NULL,
    [wCageDailyBal]        NUMERIC (22, 4) NULL,
    [wCageMthBal]          NUMERIC (22, 4) NULL,
    [wCurrCode]            CHAR (3)        NOT NULL,
    [wFxRate]              NUMERIC (12, 6) NOT NULL,
    [wIsMthInterestRoll]   CHAR (1)        NULL,
    [wIsLocalCapital]      CHAR (1)        NULL,
    [wAuthBy]              BIGINT          NULL,
    [wFxRateChip]          NUMERIC (12, 6) NOT NULL,
    [wRollingHKD]          NUMERIC (22, 4) NOT NULL,
    [wTelbSessionID]       VARCHAR (35)    NULL,
    CONSTRAINT [PK_eRollTranDtl_1] PRIMARY KEY NONCLUSTERED ([RowID] ASC)
);






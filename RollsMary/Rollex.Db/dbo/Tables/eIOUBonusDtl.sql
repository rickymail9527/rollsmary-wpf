CREATE TABLE [dbo].[eIOUBonusDtl] (
    [RowID]                    BIGINT          IDENTITY (1, 1) NOT NULL,
    [wCompNo]                  INT             NOT NULL,
    [wRollTranNo]              VARCHAR (14)    NOT NULL,
    [wYearMth_Create]          VARCHAR (6)     NULL,
    [wAgentCodeIn_Gain]        VARCHAR (14)    NULL,
    [wRolling]                 NUMERIC (18, 6) NULL,
    [wComm_Cash]               NUMERIC (18, 6) NULL,
    [wComm_IOU]                NUMERIC (18, 6) NULL,
    [wComm_Share]              NUMERIC (18, 6) NULL,
    [wComm_CIOU]               NUMERIC (18, 6) NULL,
    [wPartialPercentage]       NUMERIC (5, 2)  NULL,
    [wCommGain_Cash]           NUMERIC (18, 6) NULL,
    [wCommGain_IOU]            NUMERIC (18, 6) NULL,
    [wCommGain_Share]          NUMERIC (18, 6) NULL,
    [wCommGain_CIOU]           NUMERIC (18, 6) NULL,
    [wYearMth_Complete]        VARCHAR (6)     NULL,
    [wSettleTranNo]            VARCHAR (14)    NULL,
    [wType]                    VARCHAR (10)    NULL,
    [wStatus]                  VARCHAR (8)     NULL,
    [wUpdBy]                   BIGINT          NOT NULL,
    [wUpdDt]                   DATETIME2 (7)   DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wRollTypeCode]            VARCHAR (5)     NULL,
    [wCurrCode]                VARCHAR (3)     NULL,
    [wFxRate]                  NUMERIC (12, 6) NULL,
    [wFxRateCurrToLocal]       NUMERIC (12, 6) NULL,
    [wFxRateDivideCurrToLocal] NUMERIC (12, 6) NULL,
    [wRollingOrg]              NUMERIC (18, 4) NULL,
    [wComm_MIOU]               NUMERIC (18, 6) NULL,
    [wCommGain_MIOU]           NUMERIC (18, 6) NULL,
    CONSTRAINT [PK__eIOUBonu__FFEE7451458BB384] PRIMARY KEY CLUSTERED ([RowID] ASC) WITH (DATA_COMPRESSION = PAGE)
);


















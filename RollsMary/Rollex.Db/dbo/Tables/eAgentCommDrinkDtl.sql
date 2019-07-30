CREATE TABLE [dbo].[eAgentCommDrinkDtl] (
    [RowID]                    BIGINT          IDENTITY (1, 1) NOT NULL,
    [wCompNo]                  INT             NOT NULL,
    [wAgentCodeIn]             VARCHAR (14)    NOT NULL,
    [wDnAgentCodeIn]           VARCHAR (14)    NULL,
    [wYearMth]                 VARCHAR (6)     NOT NULL,
    [wRollTypeCode]            VARCHAR (5)     NULL,
    [wTableType]               VARCHAR (10)    NULL,
    [wPlayType]                VARCHAR (10)    NULL,
    [wChipCode]                VARCHAR (10)    NULL,
    [wCurr]                    VARCHAR (3)     NULL,
    [wCustType]                VARCHAR (1)     NULL,
    [wCurrCodeLocal]           VARCHAR (3)     NULL,
    [wFxRateCurrToLocal]       NUMERIC (12, 6) NULL,
    [wFxRateDivideCurrToLocal] NUMERIC (12, 6) NULL,
    [wCommRate]                NUMERIC (18, 6) NULL,
    [wDrinkRate]               NUMERIC (18, 6) NULL,
    [wRollingOrg]              NUMERIC (22, 4) NULL,
    [wCommOrg]                 NUMERIC (18, 4) NULL,
    [wDrinkShareOrg]           NUMERIC (18, 4) NULL,
    [wDrinkNonShareOrg]        NUMERIC (18, 4) NULL,
    [wRolling]                 NUMERIC (22, 4) NULL,
    [wComm]                    NUMERIC (18, 4) NULL,
    [wDrinkShare]              NUMERIC (18, 4) NULL,
    [wDrinkNonShare]           NUMERIC (18, 4) NULL,
    [wDrinkGrp]                INT             NULL,
    [wIsBonus]                 CHAR (1)        NULL,
    [wBonusType]               VARCHAR (10)    NULL,
    [wCondition]               VARCHAR (5)     NULL,
    [wRollTranNo]              VARCHAR (14)    NULL,
    [wSettleCurrCode]          VARCHAR (3)     NULL,
    [wFxRateCurrToHKD]         NUMERIC (12, 6) NULL,
    [wFxRateDivideCurrToHKD]   NUMERIC (12, 6) NULL,
    [wCommDeductPriority]      SMALLINT        NULL,
    [wIsLocalCapital]          CHAR (1)        NULL,
    [wShowType]                VARCHAR (3)     NULL,
    [wIsTelbRolling]           CHAR (1)        CONSTRAINT [DF_eAgentCommDrinkDtl_wIsSCGunner1] DEFAULT ('N') NOT NULL,
    [wIsSCGunner]              CHAR (1)        CONSTRAINT [DF_eAgentCommDrinkDtl_wIsSCGunner] DEFAULT ('N') NOT NULL,
    [wPointSettleType]         VARCHAR (10)    CONSTRAINT [DF_eAgentCommDrinkDtl_wPointSettleType] DEFAULT ('') NOT NULL,
    [wCageCodeIn]              VARCHAR (14)    CONSTRAINT [DF_eAgentCommDrinkDtl_wCageCodeIn] DEFAULT ('') NOT NULL,
    CONSTRAINT [eAgentCommDrinkDtl_pk] PRIMARY KEY CLUSTERED ([RowID] ASC) ON [PRIMARY]
);














GO
CREATE NONCLUSTERED INDEX [PI_eAgentCommDrinkDtl01]
    ON [dbo].[eAgentCommDrinkDtl]([wAgentCodeIn] ASC, [wYearMth] ASC);


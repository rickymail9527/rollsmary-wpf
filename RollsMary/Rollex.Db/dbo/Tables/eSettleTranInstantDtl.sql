CREATE TABLE [dbo].[eSettleTranInstantDtl] (
    [RowID]                      BIGINT          NOT NULL,
    [wCompNo]                    INT             NOT NULL,
    [wCageCodeIn]                VARCHAR (14)    NOT NULL,
    [wSettleTranNo]              VARCHAR (25)    NULL,
    [wYearMth]                   VARCHAR (6)     NULL,
    [wDate]                      DATE            NULL,
    [wCurDateTime]               DATETIME2 (7)   DEFAULT ([dbo].[fnUTC8Now]()) NULL,
    [wShift]                     CHAR (10)       NULL,
    [wSettleType]                VARCHAR (2)     NULL,
    [wSettleCompNo]              INT             NULL,
    [wAgentCodeIn]               VARCHAR (14)    NULL,
    [wDnAgentCodeIn]             VARCHAR (14)    NULL,
    [wCurrCode]                  VARCHAR (3)     NULL,
    [wC_Roll]                    NUMERIC (18, 4) NULL,
    [wC_CommRate]                NUMERIC (18, 6) NULL,
    [wC_DrinkRate]               NUMERIC (18, 6) NULL,
    [wC_Comm]                    NUMERIC (18, 4) NULL,
    [wC_Drink]                   NUMERIC (18, 4) NULL,
    [wS_Roll]                    NUMERIC (18, 4) NULL,
    [wS_CommRate]                NUMERIC (18, 6) NULL,
    [wS_DrinkRate]               NUMERIC (18, 6) NULL,
    [wS_Comm]                    NUMERIC (18, 4) NULL,
    [wS_Drink]                   NUMERIC (18, 4) NULL,
    [wI_Roll]                    NUMERIC (18, 4) NULL,
    [wI_CommRate]                NUMERIC (18, 6) NULL,
    [wI_DrinkRate]               NUMERIC (18, 6) NULL,
    [wI_Comm]                    NUMERIC (18, 4) NULL,
    [wI_Drink]                   NUMERIC (18, 4) NULL,
    [wCI_CommRate]               NUMERIC (18, 6) NULL,
    [wCI_DrinkRate]              NUMERIC (18, 6) NULL,
    [wCI_Roll]                   NUMERIC (18, 4) NULL,
    [wCI_Comm]                   NUMERIC (18, 4) NULL,
    [wCI_Drink]                  NUMERIC (18, 4) NULL,
    [wBFDrink]                   NUMERIC (18, 4) NULL,
    [wBFDrinkDeduct]             NUMERIC (18, 4) NULL,
    [wBFExp]                     NUMERIC (18, 4) NULL,
    [wBFExpDeduct]               NUMERIC (18, 4) NULL,
    [wPenalty]                   NUMERIC (18, 4) NULL,
    [wPenaltyDeduct]             NUMERIC (18, 4) NULL,
    [wCurTotComm]                NUMERIC (18, 4) NULL,
    [wCurTotDrink]               NUMERIC (18, 4) NULL,
    [wCurTotExp]                 NUMERIC (18, 4) NULL,
    [wDrinkToNextMonth]          NUMERIC (18, 4) NULL,
    [wDrinkToCash]               NUMERIC (18, 4) NULL,
    [wDrinkRemain]               NUMERIC (18, 4) NULL,
    [wExpRemain]                 NUMERIC (18, 4) NULL,
    [wCommission]                NUMERIC (18, 4) NULL,
    [wCommissionCutoff]          NUMERIC (18, 4) NULL,
    [wTranType]                  VARCHAR (3)     NULL,
    [wStatus]                    CHAR (1)        DEFAULT ('O') NOT NULL,
    [wUpdBy]                     BIGINT          NULL,
    [wUpdDt]                     DATETIME2 (7)   DEFAULT ([dbo].[fnUTC8Now]()) NULL,
    [wCurTotExp_Card]            NUMERIC (18, 4) NULL,
    [wDrinkGrp]                  INT             NULL,
    [wSettleLevel]               INT             NULL,
    [wSettleLineGrp]             NVARCHAR (10)   NULL,
    [wBonusType]                 VARCHAR (10)    NULL,
    [wCondition]                 VARCHAR (5)     NULL,
    [wCurTotDrinkRemain]         NUMERIC (18, 4) NULL,
    [wRefRowID]                  BIGINT          NULL,
    [wFxRate]                    NUMERIC (12, 6) NULL,
    [wLocationGrp]               VARCHAR (15)    NULL,
    [wGlobalPointFxRateToLocal]  NUMERIC (12, 6) NULL,
    [wGlobalPoint_InHKD]         NUMERIC (18, 4) NULL,
    [wGlobalPoint_InForeignCurr] NUMERIC (18, 4) NULL,
    [wTableType]                 VARCHAR (10)    NULL,
    [wCurrCodeLocal]             VARCHAR (3)     NULL,
    [wFxRateCurrToLocal]         NUMERIC (12, 6) NULL,
    [wFxRateDivideCurrToLocal]   NUMERIC (12, 6) NULL,
    [wFxRateCurrToHKD]           NUMERIC (12, 6) NULL,
    [wFxRateDivideCurrToHKD]     NUMERIC (12, 6) NULL,
    [wCommissionHKD]             NUMERIC (18, 4) NULL,
    [wCommissionCutoffHKD]       NUMERIC (18, 4) NULL,
    [wCardCode]                  NVARCHAR (5)    NULL,
    [wC_Roll_A_Play]             NUMERIC (18, 4) NULL,
    [wC_Comm_A_Play]             NUMERIC (18, 4) NULL,
    [wC_Roll_B_Play]             NUMERIC (18, 4) NULL,
    [wC_Comm_B_Play]             NUMERIC (18, 4) NULL,
    [wC_Roll_BX_Play]            NUMERIC (18, 4) NULL,
    [wC_Comm_BX_Play]            NUMERIC (18, 4) NULL,
    [wC_Roll_B_BX_Play]          NUMERIC (18, 4) NULL,
    [wC_Comm_B_BX_Play]          NUMERIC (18, 4) NULL,
    [wPlayType]                  VARCHAR (10)    NULL,
    [wIsMthInterestRoll]         CHAR (1)        DEFAULT ('N') NOT NULL,
    [wIsLocalCapital]            CHAR (1)        DEFAULT ('N') NOT NULL,
    [wRefNoBPlay]                VARCHAR (200)   NULL,
    [wMI_Roll]                   NUMERIC (18, 4) NULL,
    [wMI_DrinkRate]              NUMERIC (18, 6) NULL,
    [wMI_Drink]                  NUMERIC (18, 4) NULL,
    [wMI_CommRate]               NUMERIC (18, 6) NULL,
    [wMI_Comm]                   NUMERIC (18, 4) NULL,
    [wMI_Roll_A_Play]            NUMERIC (18, 4) NULL,
    [wMI_Comm_A_Play]            NUMERIC (18, 4) NULL,
    [wMI_Roll_B_Play]            NUMERIC (18, 4) NULL,
    [wMI_Comm_B_Play]            NUMERIC (18, 4) NULL,
    [wMI_Roll_BX_Play]           NUMERIC (18, 4) NULL,
    [wMI_Comm_BX_Play]           NUMERIC (18, 4) NULL,
    [wMI_Roll_B_BX_Play]         NUMERIC (18, 4) NULL,
    [wMI_Comm_B_BX_Play]         NUMERIC (18, 4) NULL,
    [wTelbSessionID]             BIGINT          NULL,
    [wFxRateChip]                NUMERIC (12, 6) CONSTRAINT [DF_eSettleTranInstantDtl_wFxRateChip] DEFAULT ((1)) NOT NULL,
    CONSTRAINT [PK__eSettleT_Instant__FFEE745172687B9C] PRIMARY KEY CLUSTERED ([RowID] ASC)
);


























GO



GO
CREATE NONCLUSTERED INDEX [PI_eSettleTranInstantDtl02]
    ON [dbo].[eSettleTranInstantDtl]([wSettleTranNo] ASC, [wAgentCodeIn] ASC);


GO
CREATE NONCLUSTERED INDEX [PI_eSettleTranInstantDtl01]
    ON [dbo].[eSettleTranInstantDtl]([wSettleTranNo] ASC);


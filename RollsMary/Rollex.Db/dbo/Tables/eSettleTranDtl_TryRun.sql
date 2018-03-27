CREATE TABLE [dbo].[eSettleTranDtl_TryRun] (
    [RowID]                         BIGINT          NOT NULL,
    [wCompNo]                       INT             NOT NULL,
    [wCageCodeIn]                   VARCHAR (14)    NOT NULL,
    [wSettleTranNo]                 VARCHAR (14)    NULL,
    [wYearMth]                      VARCHAR (6)     NULL,
    [wDate]                         DATE            NULL,
    [wCurDateTime]                  DATETIME2 (7)   CONSTRAINT [DF__eSettleTr__wCurD__0F8D3381] DEFAULT ([dbo].[fnUTC8Now]()) NULL,
    [wShift]                        CHAR (1)        NULL,
    [wSettleType]                   VARCHAR (1)     NULL,
    [wSettleCompNo]                 INT             NULL,
    [wAgentCodeIn]                  VARCHAR (14)    CONSTRAINT [DF__eSettleTr__wAgen__5634BA94] DEFAULT ('') NULL,
    [wDnAgentCodeIn]                VARCHAR (14)    CONSTRAINT [DF__eSettleTr__wDnAg__5728DECD] DEFAULT ('') NULL,
    [wCurrCode]                     VARCHAR (3)     CONSTRAINT [DF__eSettleTr__wCurr__2B6BEECE] DEFAULT ('') NULL,
    [wCurrCodeLocal]                VARCHAR (3)     CONSTRAINT [DF__eSettleTr__wCurr__2C601307] DEFAULT ('') NULL,
    [wFxRateCurrToLocal]            NUMERIC (12, 6) NULL,
    [wFxRateDivideCurrToLocal]      NUMERIC (12, 6) NULL,
    [wC_RollOrg]                    NUMERIC (18, 4) CONSTRAINT [DF__eSettleTr__wC_Ro__5A054B78] DEFAULT ((0)) NOT NULL,
    [wC_Roll]                       NUMERIC (18, 4) CONSTRAINT [DF__eSettleTr__wC_Ro__5AF96FB1] DEFAULT ((0)) NULL,
    [wC_CommRate]                   NUMERIC (18, 6) CONSTRAINT [DF__eSettleTr__wC_Co__5BED93EA] DEFAULT ((0)) NULL,
    [wC_DrinkRate]                  NUMERIC (18, 6) CONSTRAINT [DF__eSettleTr__wC_Dr__5CE1B823] DEFAULT ((0)) NULL,
    [wC_CommOrg]                    NUMERIC (18, 4) CONSTRAINT [DF_eSettleTranDtl_TryRun_wC_CommOrg] DEFAULT ((0)) NULL,
    [wC_DrinkOrg]                   NUMERIC (18, 4) CONSTRAINT [DF_eSettleTranDtl_TryRun_wC_DrinkOrg] DEFAULT ((0)) NULL,
    [wC_Comm]                       NUMERIC (18, 4) CONSTRAINT [DF__eSettleTr__wC_Co__5DD5DC5C] DEFAULT ((0)) NULL,
    [wC_Drink]                      NUMERIC (18, 4) CONSTRAINT [DF__eSettleTr__wC_Dr__5ECA0095] DEFAULT ((0)) NULL,
    [wS_RollOrg]                    NUMERIC (18, 4) CONSTRAINT [DF__eSettleTr__wS_Ro__5FBE24CE] DEFAULT ((0)) NOT NULL,
    [wS_Roll]                       NUMERIC (18, 4) CONSTRAINT [DF__eSettleTr__wS_Ro__60B24907] DEFAULT ((0)) NULL,
    [wS_CommRate]                   NUMERIC (18, 6) CONSTRAINT [DF__eSettleTr__wS_Co__61A66D40] DEFAULT ((0)) NULL,
    [wS_DrinkRate]                  NUMERIC (18, 6) CONSTRAINT [DF__eSettleTr__wS_Dr__629A9179] DEFAULT ((0)) NULL,
    [wS_CommOrg]                    NUMERIC (18, 4) CONSTRAINT [DF_eSettleTranDtl_TryRun_wS_CommOrg] DEFAULT ((0)) NULL,
    [wS_DrinkOrg]                   NUMERIC (18, 4) CONSTRAINT [DF_eSettleTranDtl_TryRun_wS_DrinkOrg] DEFAULT ((0)) NULL,
    [wS_Comm]                       NUMERIC (18, 4) CONSTRAINT [DF__eSettleTr__wS_Co__638EB5B2] DEFAULT ((0)) NULL,
    [wS_Drink]                      NUMERIC (18, 4) CONSTRAINT [DF__eSettleTr__wS_Dr__6482D9EB] DEFAULT ((0)) NULL,
    [wI_RollOrg]                    NUMERIC (18, 4) CONSTRAINT [DF__eSettleTr__wI_Ro__6576FE24] DEFAULT ((0)) NOT NULL,
    [wI_Roll]                       NUMERIC (18, 4) CONSTRAINT [DF__eSettleTr__wI_Ro__666B225D] DEFAULT ((0)) NULL,
    [wI_CommRate]                   NUMERIC (18, 6) CONSTRAINT [DF__eSettleTr__wI_Co__675F4696] DEFAULT ((0)) NULL,
    [wI_DrinkRate]                  NUMERIC (18, 6) CONSTRAINT [DF__eSettleTr__wI_Dr__68536ACF] DEFAULT ((0)) NULL,
    [wI_CommOrg]                    NUMERIC (18, 4) CONSTRAINT [DF_eSettleTranDtl_TryRun_wI_CommOrg] DEFAULT ((0)) NULL,
    [wI_DrinkOrg]                   NUMERIC (18, 4) CONSTRAINT [DF_eSettleTranDtl_TryRun_wI_DrinkOrg] DEFAULT ((0)) NULL,
    [wI_Comm]                       NUMERIC (18, 4) CONSTRAINT [DF__eSettleTr__wI_Co__69478F08] DEFAULT ((0)) NULL,
    [wI_Drink]                      NUMERIC (18, 4) CONSTRAINT [DF__eSettleTr__wI_Dr__6A3BB341] DEFAULT ((0)) NULL,
    [wCI_RollOrg]                   NUMERIC (18, 4) CONSTRAINT [DF__eSettleTr__wCI_R__6C23FBB3] DEFAULT ((0)) NOT NULL,
    [wCI_Roll]                      NUMERIC (18, 4) CONSTRAINT [DF__eSettleTr__wCI_R__6D181FEC] DEFAULT ((0)) NULL,
    [wCI_CommRate]                  NUMERIC (18, 6) NULL,
    [wCI_DrinkRate]                 NUMERIC (18, 6) CONSTRAINT [DF__eSettleTr__wCI_D__6B2FD77A] DEFAULT ((0)) NULL,
    [wCI_CommOrg]                   NUMERIC (18, 4) CONSTRAINT [DF_eSettleTranDtl_TryRun_wCI_CommOrg] DEFAULT ((0)) NULL,
    [wCI_DrinkOrg]                  NUMERIC (18, 4) CONSTRAINT [DF_eSettleTranDtl_TryRun_wCI_DrinkOrg] DEFAULT ((0)) NULL,
    [wCI_Comm]                      NUMERIC (18, 4) CONSTRAINT [DF__eSettleTr__wCI_C__6E0C4425] DEFAULT ((0)) NULL,
    [wCI_Drink]                     NUMERIC (18, 4) CONSTRAINT [DF__eSettleTr__wCI_D__6F00685E] DEFAULT ((0)) NULL,
    [wBFDrink]                      NUMERIC (18, 4) CONSTRAINT [DF__eSettleTr__wBFDr__6FF48C97] DEFAULT ((0)) NULL,
    [wBFDrinkDeduct]                NUMERIC (18, 4) CONSTRAINT [DF__eSettleTr__wBFDr__70E8B0D0] DEFAULT ((0)) NULL,
    [wBFExp]                        NUMERIC (18, 4) CONSTRAINT [DF__eSettleTr__wBFEx__71DCD509] DEFAULT ((0)) NULL,
    [wBFExpDeduct]                  NUMERIC (18, 4) CONSTRAINT [DF__eSettleTr__wBFEx__72D0F942] DEFAULT ((0)) NULL,
    [wPenalty]                      NUMERIC (18, 4) CONSTRAINT [DF__eSettleTr__wPena__73C51D7B] DEFAULT ((0)) NULL,
    [wPenaltyDeduct]                NUMERIC (18, 4) CONSTRAINT [DF__eSettleTr__wPena__74B941B4] DEFAULT ((0)) NULL,
    [wCurTotComm]                   NUMERIC (18, 4) CONSTRAINT [DF__eSettleTr__wCurT__75AD65ED] DEFAULT ((0)) NULL,
    [wCurTotDrink]                  NUMERIC (18, 4) CONSTRAINT [DF__eSettleTr__wCurT__76A18A26] DEFAULT ((0)) NULL,
    [wCurTotExp]                    NUMERIC (18, 4) CONSTRAINT [DF__eSettleTr__wCurT__7795AE5F] DEFAULT ((0)) NULL,
    [wDrinkToNextMonth]             NUMERIC (18, 4) CONSTRAINT [DF__eSettleTr__wDrin__7889D298] DEFAULT ((0)) NULL,
    [wDrinkToCash]                  NUMERIC (18, 4) CONSTRAINT [DF__eSettleTr__wDrin__797DF6D1] DEFAULT ((0)) NULL,
    [wDrinkRemain]                  NUMERIC (18, 4) CONSTRAINT [DF__eSettleTr__wDrin__7A721B0A] DEFAULT ((0)) NULL,
    [wExpRemain]                    NUMERIC (18, 4) CONSTRAINT [DF__eSettleTr__wExpR__7B663F43] DEFAULT ((0)) NULL,
    [wCommission]                   NUMERIC (18, 4) CONSTRAINT [DF__eSettleTr__wComm__7C5A637C] DEFAULT ((0)) NULL,
    [wCommissionCutoff]             NUMERIC (18, 4) CONSTRAINT [DF__eSettleTr__wComm__7D4E87B5] DEFAULT ((0)) NULL,
    [wTranType]                     CHAR (1)        NULL,
    [wStatus]                       CHAR (1)        CONSTRAINT [DF__eSettleTr__wStat__7E42ABEE] DEFAULT ('O') NOT NULL,
    [wUpdBy]                        BIGINT          NULL,
    [wUpdDt]                        DATETIME2 (7)   NULL,
    [wCurTotExp_Card]               NUMERIC (18, 4) CONSTRAINT [DF__eSettleTr__wCurT__7F36D027] DEFAULT ((0)) NULL,
    [wDrinkGrp]                     INT             NULL,
    [wSettleLevel]                  INT             NULL,
    [wSettleLineGrp]                NVARCHAR (10)   NULL,
    [wBonusType]                    VARCHAR (10)    NULL,
    [wCondition]                    VARCHAR (5)     NULL,
    [wCurTotDrinkRemain]            NUMERIC (18, 4) CONSTRAINT [DF__eSettleTr__wCurT__002AF460] DEFAULT ((0)) NULL,
    [wDrinkToCashRate]              NUMERIC (18, 4) CONSTRAINT [DF__eSettleTr__wDrin__011F1899] DEFAULT ((0)) NULL,
    [wLocationGrp]                  VARCHAR (15)    NULL,
    [wTableType]                    VARCHAR (10)    NULL,
    [wCurTotExp_Org]                NUMERIC (18, 4) NULL,
    [wCurTotExp_CardOrg]            NUMERIC (18, 4) NULL,
    [wCurTotExpFxRate]              NUMERIC (12, 6) NULL,
    [wGlobalPoint_InHKD]            NUMERIC (18, 4) NULL,
    [wGlobalPointUse_InHKD]         NUMERIC (18, 4) NULL,
    [wGlobalPointUse_InForeignCurr] NUMERIC (18, 4) NULL,
    [wGlobalPointFxRateToLocal]     NUMERIC (12, 6) NULL,
    [wFxRateCurrToHKD]              NUMERIC (12, 6) NULL,
    [wFxRateDivideCurrToHKD]        NUMERIC (12, 6) NULL,
    [wCommissionCutoffHKD]          NUMERIC (18, 4) NULL,
    [wExpRemainFinal_Normal]        NUMERIC (18, 4) NULL,
    [wExpRemainFinal_Card]          NUMERIC (18, 4) NULL,
    [wDrinkShareExpirePeriod]       VARCHAR (6)     NULL,
    [wDrinkNonShareExpirePeriod]    VARCHAR (6)     NULL,
    [wPlayType]                     VARCHAR (10)    NULL,
    [wChipCode]                     VARCHAR (10)    NULL,
    [wShowType]                     VARCHAR (3)     NULL,
    [wCustType]                     CHAR (1)        NULL,
    [wBFExpRemain]                  NUMERIC (18, 4) DEFAULT ((0)) NOT NULL,
    [wBFExpRemainFinal_Normal]      NUMERIC (18, 4) DEFAULT ((0)) NOT NULL,
    [wBFExpRemainFinal_Card]        NUMERIC (18, 4) DEFAULT ((0)) NOT NULL,
    [wMI_RollOrg]                   NUMERIC (18, 4) CONSTRAINT [DF_eSettleTranDtl_TryRun_wMI_RollOrg] DEFAULT ((0)) NULL,
    [wMI_Roll]                      NUMERIC (18, 4) CONSTRAINT [DF_eSettleTranDtl_TryRun_wMI_Roll] DEFAULT ((0)) NULL,
    [wMI_CommRate]                  NUMERIC (18, 6) NULL,
    [wMI_DrinkRate]                 NUMERIC (18, 6) CONSTRAINT [DF_eSettleTranDtl_TryRun_wMI_DrinkRate] DEFAULT ((0)) NULL,
    [wMI_CommOrg]                   NUMERIC (18, 4) CONSTRAINT [DF_eSettleTranDtl_TryRun_wMI_CommOrg] DEFAULT ((0)) NULL,
    [wMI_DrinkOrg]                  NUMERIC (18, 4) CONSTRAINT [DF_eSettleTranDtl_TryRun_wMI_DrinkOrg] DEFAULT ((0)) NULL,
    [wMI_Comm]                      NUMERIC (18, 4) CONSTRAINT [DF_eSettleTranDtl_TryRun_wMI_Comm] DEFAULT ((0)) NULL,
    [wMI_Drink]                     NUMERIC (18, 4) CONSTRAINT [DF_eSettleTranDtl_TryRun_wMI_Drink] DEFAULT ((0)) NULL,
    [wIsLocalCapital]               VARCHAR (1)     CONSTRAINT [DF_eSettleTranDtl_TryRun_wIsLocalCapital] DEFAULT ('') NOT NULL,
    [wSettleCageCodeIn]             VARCHAR (14)    CONSTRAINT [DF_eSettleTranDtl_TryRun_wSettleCageCodeIn] DEFAULT ('') NOT NULL,
    CONSTRAINT [PK__eSettleT__FFEE7451E315B516] PRIMARY KEY CLUSTERED ([RowID] ASC) ON [PRIMARY]
);




























GO



GO
CREATE NONCLUSTERED INDEX [PI_eSettleTranTryRun02]
    ON [dbo].[eSettleTranDtl_TryRun]([wYearMth] ASC, [wAgentCodeIn] ASC, [wTranType] ASC)
    INCLUDE([wSettleCompNo], [wCurTotDrinkRemain], [wLocationGrp]);


GO
CREATE NONCLUSTERED INDEX [PI_eSettleTranDtl_TryRun_01]
    ON [dbo].[eSettleTranDtl_TryRun]([wSettleLineGrp] ASC, [wYearMth] ASC, [wLocationGrp] ASC, [wAgentCodeIn] ASC);


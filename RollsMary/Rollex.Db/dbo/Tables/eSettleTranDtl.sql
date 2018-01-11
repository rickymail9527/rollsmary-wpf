CREATE TABLE [dbo].[eSettleTranDtl] (
    [RowID]                         BIGINT          NOT NULL,
    [wCompNo]                       INT             NOT NULL,
    [wCageCodeIn]                   VARCHAR (14)    NOT NULL,
    [wSettleTranNo]                 VARCHAR (14)    NULL,
    [wYearMth]                      VARCHAR (6)     NULL,
    [wDate]                         DATE            NULL,
    [wCurDateTime]                  DATETIME2 (7)   CONSTRAINT [DF__eSettleTr__wCurD__0DA4EB0F] DEFAULT ([dbo].[fnUTC8Now]()) NULL,
    [wShift]                        CHAR (1)        NULL,
    [wSettleType]                   VARCHAR (1)     NULL,
    [wSettleCompNo]                 INT             NULL,
    [wAgentCodeIn]                  VARCHAR (14)    CONSTRAINT [DF__eSettleTr__wAgen__2A563856] DEFAULT ('') NULL,
    [wDnAgentCodeIn]                VARCHAR (14)    CONSTRAINT [DF__eSettleTr__wDnAg__2B4A5C8F] DEFAULT ('') NULL,
    [wCurrCode]                     VARCHAR (3)     CONSTRAINT [DF__eSettleTr__wCurr__2983A65C] DEFAULT ('') NULL,
    [wCurrCodeLocal]                VARCHAR (3)     CONSTRAINT [DF_eSettleTranDtl_wCurrCodeLocal] DEFAULT ('') NULL,
    [wFxRateCurrToLocal]            NUMERIC (12, 6) NULL,
    [wFxRateDivideCurrToLocal]      NUMERIC (12, 6) NULL,
    [wC_RollOrg]                    NUMERIC (18, 4) CONSTRAINT [DF__eSettleTr__wC_Ro__2E26C93A] DEFAULT ((0)) NOT NULL,
    [wC_Roll]                       NUMERIC (18, 4) CONSTRAINT [DF__eSettleTr__wC_Ro__2F1AED73] DEFAULT ((0)) NULL,
    [wC_CommRate]                   NUMERIC (18, 6) CONSTRAINT [DF__eSettleTr__wC_Co__300F11AC] DEFAULT ((0)) NULL,
    [wC_DrinkRate]                  NUMERIC (18, 6) CONSTRAINT [DF__eSettleTr__wC_Dr__310335E5] DEFAULT ((0)) NULL,
    [wC_CommOrg]                    NUMERIC (18, 4) CONSTRAINT [DF_eSettleTranDtl_wC_CommOrg] DEFAULT ((0)) NULL,
    [wC_DrinkOrg]                   NUMERIC (18, 4) CONSTRAINT [DF_eSettleTranDtl_wC_DrinkOrg] DEFAULT ((0)) NULL,
    [wC_Comm]                       NUMERIC (18, 4) CONSTRAINT [DF__eSettleTr__wC_Co__31F75A1E] DEFAULT ((0)) NULL,
    [wC_Drink]                      NUMERIC (18, 4) CONSTRAINT [DF__eSettleTr__wC_Dr__32EB7E57] DEFAULT ((0)) NULL,
    [wS_RollOrg]                    NUMERIC (18, 4) CONSTRAINT [DF__eSettleTr__wS_Ro__33DFA290] DEFAULT ((0)) NOT NULL,
    [wS_Roll]                       NUMERIC (18, 4) CONSTRAINT [DF__eSettleTr__wS_Ro__34D3C6C9] DEFAULT ((0)) NULL,
    [wS_CommRate]                   NUMERIC (18, 6) CONSTRAINT [DF__eSettleTr__wS_Co__35C7EB02] DEFAULT ((0)) NULL,
    [wS_DrinkRate]                  NUMERIC (18, 6) CONSTRAINT [DF__eSettleTr__wS_Dr__36BC0F3B] DEFAULT ((0)) NULL,
    [wS_CommOrg]                    NUMERIC (18, 4) CONSTRAINT [DF_eSettleTranDtl_wS_CommOrg] DEFAULT ((0)) NULL,
    [wS_DrinkOrg]                   NUMERIC (18, 4) CONSTRAINT [DF_eSettleTranDtl_wS_DrinkOrg] DEFAULT ((0)) NULL,
    [wS_Comm]                       NUMERIC (18, 4) CONSTRAINT [DF__eSettleTr__wS_Co__37B03374] DEFAULT ((0)) NULL,
    [wS_Drink]                      NUMERIC (18, 4) CONSTRAINT [DF__eSettleTr__wS_Dr__38A457AD] DEFAULT ((0)) NULL,
    [wI_RollOrg]                    NUMERIC (18, 4) CONSTRAINT [DF__eSettleTr__wI_Ro__39987BE6] DEFAULT ((0)) NOT NULL,
    [wI_Roll]                       NUMERIC (18, 4) CONSTRAINT [DF__eSettleTr__wI_Ro__3A8CA01F] DEFAULT ((0)) NULL,
    [wI_CommRate]                   NUMERIC (18, 6) CONSTRAINT [DF__eSettleTr__wI_Co__3B80C458] DEFAULT ((0)) NULL,
    [wI_DrinkRate]                  NUMERIC (18, 6) CONSTRAINT [DF__eSettleTr__wI_Dr__3C74E891] DEFAULT ((0)) NULL,
    [wI_CommOrg]                    NUMERIC (18, 4) CONSTRAINT [DF_eSettleTranDtl_wI_CommOrg] DEFAULT ((0)) NULL,
    [wI_DrinkOrg]                   NUMERIC (18, 4) CONSTRAINT [DF_eSettleTranDtl_wI_DrinkOrg] DEFAULT ((0)) NULL,
    [wI_Comm]                       NUMERIC (18, 4) CONSTRAINT [DF__eSettleTr__wI_Co__3D690CCA] DEFAULT ((0)) NULL,
    [wI_Drink]                      NUMERIC (18, 4) CONSTRAINT [DF__eSettleTr__wI_Dr__3E5D3103] DEFAULT ((0)) NULL,
    [wCI_RollOrg]                   NUMERIC (18, 4) CONSTRAINT [DF__eSettleTr__wCI_R__40457975] DEFAULT ((0)) NOT NULL,
    [wCI_Roll]                      NUMERIC (18, 4) CONSTRAINT [DF__eSettleTr__wCI_R__41399DAE] DEFAULT ((0)) NULL,
    [wCI_CommRate]                  NUMERIC (18, 6) NULL,
    [wCI_DrinkRate]                 NUMERIC (18, 6) CONSTRAINT [DF__eSettleTr__wCI_D__3F51553C] DEFAULT ((0)) NULL,
    [wCI_CommOrg]                   NUMERIC (18, 4) CONSTRAINT [DF_eSettleTranDtl_wCI_CommOrg] DEFAULT ((0)) NULL,
    [wCI_DrinkOrg]                  NUMERIC (18, 4) CONSTRAINT [DF_eSettleTranDtl_wCI_DrinkOrg] DEFAULT ((0)) NULL,
    [wCI_Comm]                      NUMERIC (18, 4) CONSTRAINT [DF__eSettleTr__wCI_C__422DC1E7] DEFAULT ((0)) NULL,
    [wCI_Drink]                     NUMERIC (18, 4) CONSTRAINT [DF__eSettleTr__wCI_D__4321E620] DEFAULT ((0)) NULL,
    [wBFDrink]                      NUMERIC (18, 4) CONSTRAINT [DF__eSettleTr__wBFDr__44160A59] DEFAULT ((0)) NULL,
    [wBFDrinkDeduct]                NUMERIC (18, 4) CONSTRAINT [DF__eSettleTr__wBFDr__450A2E92] DEFAULT ((0)) NULL,
    [wBFExp]                        NUMERIC (18, 4) CONSTRAINT [DF__eSettleTr__wBFEx__45FE52CB] DEFAULT ((0)) NULL,
    [wBFExpDeduct]                  NUMERIC (18, 4) CONSTRAINT [DF__eSettleTr__wBFEx__46F27704] DEFAULT ((0)) NULL,
    [wPenalty]                      NUMERIC (18, 4) CONSTRAINT [DF__eSettleTr__wPena__47E69B3D] DEFAULT ((0)) NULL,
    [wPenaltyDeduct]                NUMERIC (18, 4) CONSTRAINT [DF__eSettleTr__wPena__48DABF76] DEFAULT ((0)) NULL,
    [wCurTotComm]                   NUMERIC (18, 4) CONSTRAINT [DF__eSettleTr__wCurT__49CEE3AF] DEFAULT ((0)) NULL,
    [wCurTotDrink]                  NUMERIC (18, 4) CONSTRAINT [DF__eSettleTr__wCurT__4AC307E8] DEFAULT ((0)) NULL,
    [wCurTotExp]                    NUMERIC (18, 4) CONSTRAINT [DF__eSettleTr__wCurT__4BB72C21] DEFAULT ((0)) NULL,
    [wDrinkToNextMonth]             NUMERIC (18, 4) CONSTRAINT [DF__eSettleTr__wDrin__4CAB505A] DEFAULT ((0)) NULL,
    [wDrinkToCash]                  NUMERIC (18, 4) CONSTRAINT [DF__eSettleTr__wDrin__4D9F7493] DEFAULT ((0)) NULL,
    [wDrinkRemain]                  NUMERIC (18, 4) CONSTRAINT [DF__eSettleTr__wDrin__4E9398CC] DEFAULT ((0)) NULL,
    [wExpRemain]                    NUMERIC (18, 4) CONSTRAINT [DF__eSettleTr__wExpR__4F87BD05] DEFAULT ((0)) NULL,
    [wCommission]                   NUMERIC (18, 4) CONSTRAINT [DF__eSettleTr__wComm__507BE13E] DEFAULT ((0)) NULL,
    [wCommissionCutoff]             NUMERIC (18, 4) CONSTRAINT [DF__eSettleTr__wComm__51700577] DEFAULT ((0)) NULL,
    [wTranType]                     CHAR (1)        NULL,
    [wStatus]                       CHAR (1)        CONSTRAINT [DF__eSettleTr__wStat__526429B0] DEFAULT ('O') NOT NULL,
    [wUpdBy]                        BIGINT          NULL,
    [wUpdDt]                        DATETIME2 (7)   CONSTRAINT [DF__eSettleTr__wUpdD__0E990F48] DEFAULT ([dbo].[fnUTC8Now]()) NULL,
    [wCurTotExp_Card]               NUMERIC (18, 4) CONSTRAINT [DF__eSettleTr__wCurT__53584DE9] DEFAULT ((0)) NULL,
    [wDrinkGrp]                     INT             NULL,
    [wSettleLevel]                  INT             NULL,
    [wSettleLineGrp]                NVARCHAR (10)   NULL,
    [wBonusType]                    VARCHAR (10)    NULL,
    [wCondition]                    VARCHAR (5)     NULL,
    [wCurTotDrinkRemain]            NUMERIC (18, 4) CONSTRAINT [DF__eSettleTr__wCurT__544C7222] DEFAULT ((0)) NULL,
    [wDrinkToCashRate]              NUMERIC (18, 4) CONSTRAINT [DF__eSettleTr__wDrin__5540965B] DEFAULT ((0)) NULL,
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
    [wPlayType]                     VARCHAR (10)    NULL,
    [wChipCode]                     VARCHAR (10)    NULL,
    [wShowType]                     VARCHAR (3)     NULL,
    [wCustType]                     CHAR (1)        NULL,
    [wBFExpRemain]                  NUMERIC (18, 4) DEFAULT ((0)) NOT NULL,
    [wBFExpRemainFinal_Normal]      NUMERIC (18, 4) DEFAULT ((0)) NOT NULL,
    [wBFExpRemainFinal_Card]        NUMERIC (18, 4) DEFAULT ((0)) NOT NULL,
    [wMI_RollOrg]                   NUMERIC (18, 4) CONSTRAINT [DF_eSettleTranDtl_wCI_RollOrg1] DEFAULT ((0)) NULL,
    [wMI_Roll]                      NUMERIC (18, 4) CONSTRAINT [DF_eSettleTranDtl_wCI_Roll1] DEFAULT ((0)) NULL,
    [wMI_CommRate]                  NUMERIC (18, 6) NULL,
    [wMI_DrinkRate]                 NUMERIC (18, 6) CONSTRAINT [DF_eSettleTranDtl_wCI_DrinkRate1] DEFAULT ((0)) NULL,
    [wMI_CommOrg]                   NUMERIC (18, 4) CONSTRAINT [DF_eSettleTranDtl_wCI_CommOrg1] DEFAULT ((0)) NULL,
    [wMI_DrinkOrg]                  NUMERIC (18, 4) CONSTRAINT [DF_eSettleTranDtl_wCI_DrinkOrg1] DEFAULT ((0)) NULL,
    [wMI_Comm]                      NUMERIC (18, 4) CONSTRAINT [DF_eSettleTranDtl_wCI_Comm1] DEFAULT ((0)) NULL,
    [wMI_Drink]                     NUMERIC (18, 4) CONSTRAINT [DF_eSettleTranDtl_wCI_Drink1] DEFAULT ((0)) NULL,
    [wIsLocalCapital]               VARCHAR (1)     CONSTRAINT [DF_eSettleTranDtl_wIsLocalCapital] DEFAULT ('') NOT NULL,
    [wSettleCageCodeIn]             VARCHAR (14)    NULL,
    CONSTRAINT [PK__eSettleT__FFEE74515DC90050] PRIMARY KEY CLUSTERED ([RowID] ASC) ON [PRIMARY]
);






























GO



GO
CREATE NONCLUSTERED INDEX [PI_eSettleTranDtl_02]
    ON [dbo].[eSettleTranDtl]([wSettleTranNo] ASC, [wAgentCodeIn] ASC);


GO
CREATE NONCLUSTERED INDEX [PI_eSettleTranDtl_01]
    ON [dbo].[eSettleTranDtl]([wSettleLineGrp] ASC, [wYearMth] ASC, [wLocationGrp] ASC, [wAgentCodeIn] ASC);


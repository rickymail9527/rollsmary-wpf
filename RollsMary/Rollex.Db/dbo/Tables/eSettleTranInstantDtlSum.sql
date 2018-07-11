CREATE TABLE [dbo].[eSettleTranInstantDtlSum] (
    [RowID]                    BIGINT          NOT NULL,
    [wSettleTranNo]            VARCHAR (20)    NULL,
    [wAgentCodeIn]             VARCHAR (14)    NULL,
    [wTranType]                VARCHAR (3)     NULL,
    [wSettleCompNo]            INT             NULL,
    [wRollType]                VARCHAR (10)    NULL,
    [wTableType]               VARCHAR (10)    NULL,
    [wPlayType]                VARCHAR (10)    NULL,
    [wChipCode]                VARCHAR (10)    NULL,
    [wCurrCode]                VARCHAR (3)     NULL,
    [wCardCode]                NVARCHAR (5)    NULL,
    [wShowType]                VARCHAR (10)    NULL,
    [wRolling]                 NUMERIC (18, 4) NULL,
    [wComm]                    NUMERIC (18, 4) NULL,
    [wCommCutOff]              NUMERIC (18, 4) NULL,
    [wCommDiff]                NUMERIC (18, 4) NULL,
    [wExpDeduct]               NUMERIC (18, 4) CONSTRAINT [DF_eSettleTranInstantDtlSum_wExpDeduct] DEFAULT ((0)) NOT NULL,
    [wBFExpDeduct]             NUMERIC (18, 4) CONSTRAINT [DF_eSettleTranInstantDtlSum_wBFExpDeduct] DEFAULT ((0)) NOT NULL,
    [wReferRID]                BIGINT          NULL,
    [wType]                    NVARCHAR (10)   NULL,
    [wIsMthInterestRoll]       CHAR (1)        CONSTRAINT [DF__eSettleTr__wIsMt__6EF7DD6B] DEFAULT ('N') NOT NULL,
    [wIsLocalCapital]          CHAR (1)        CONSTRAINT [DF__eSettleTr__wIsLo__6FEC01A4] DEFAULT ('N') NOT NULL,
    [wFxRate]                  NUMERIC (12, 6) NULL,
    [wRefNoBPlay]              VARCHAR (200)   NULL,
    [wGuid]                    VARCHAR (30)    CONSTRAINT [DF_eSettleTranInstantDtlSum_wGuid] DEFAULT ('') NOT NULL,
    [wItemCode]                VARCHAR (20)    CONSTRAINT [DF__eSettleTr__wItem__0C1FC2AC] DEFAULT ('') NULL,
    [wRpt_Macau_Share_HKD]     NUMERIC (18, 4) CONSTRAINT [DF__eSettleTr__wRpt___7BB450B9] DEFAULT ((0)) NOT NULL,
    [wRpt_Macau_Share_CNY]     NUMERIC (18, 4) CONSTRAINT [DF__eSettleTr__wRpt___7CA874F2] DEFAULT ((0)) NOT NULL,
    [wRpt_Macau_NonShare_HKD]  NUMERIC (18, 4) CONSTRAINT [DF__eSettleTr__wRpt___7D9C992B] DEFAULT ((0)) NOT NULL,
    [wRpt_Macau_NonShare_CNY]  NUMERIC (18, 4) CONSTRAINT [DF__eSettleTr__wRpt___7E90BD64] DEFAULT ((0)) NOT NULL,
    [wRpt_Philip_HKD]          NUMERIC (18, 4) CONSTRAINT [DF__eSettleTr__wRpt___7F84E19D] DEFAULT ((0)) NOT NULL,
    [wRpt_Philip_CNY]          NUMERIC (18, 4) CONSTRAINT [DF__eSettleTr__wRpt___007905D6] DEFAULT ((0)) NOT NULL,
    [wRpt_Philip_PHP]          NUMERIC (18, 4) CONSTRAINT [DF__eSettleTr__wRpt___016D2A0F] DEFAULT ((0)) NOT NULL,
    [wRpt_Aust_AUD]            NUMERIC (18, 4) CONSTRAINT [DF__eSettleTr__wRpt___02614E48] DEFAULT ((0)) NOT NULL,
    [wRpt_Aust_HKD]            NUMERIC (18, 4) CONSTRAINT [DF__eSettleTr__wRpt___03557281] DEFAULT ((0)) NOT NULL,
    [wRpt_Aust_CNY]            NUMERIC (18, 4) CONSTRAINT [DF__eSettleTr__wRpt___044996BA] DEFAULT ((0)) NOT NULL,
    [wRpt_Korea_KRW]           NUMERIC (18, 4) CONSTRAINT [DF__eSettleTr__wRpt___053DBAF3] DEFAULT ((0)) NOT NULL,
    [wRpt_Korea_CNY]           NUMERIC (18, 4) CONSTRAINT [DF__eSettleTr__wRpt___0631DF2C] DEFAULT ((0)) NOT NULL,
    [wPt_LocationGrp]          VARCHAR (15)    CONSTRAINT [DF__eSettleTr__wPt_L__0EC7252D] DEFAULT ('') NOT NULL,
    [wPt_CurrCode]             VARCHAR (3)     CONSTRAINT [DF__eSettleTr__wPt_C__0FBB4966] DEFAULT ('') NOT NULL,
    [wPt_ShareAmount]          NUMERIC (18, 4) CONSTRAINT [DF__eSettleTr__wPt_S__10AF6D9F] DEFAULT ((0)) NOT NULL,
    [wPt_NonShareAmount]       NUMERIC (18, 4) CONSTRAINT [DF__eSettleTr__wPt_N__11A391D8] DEFAULT ((0)) NOT NULL,
    [wPt_SettleLocationGrp]    VARCHAR (15)    CONSTRAINT [DF__eSettleTr__wPt_S__1297B611] DEFAULT ('') NOT NULL,
    [wPt_FxRateDaily]          NUMERIC (12, 6) CONSTRAINT [DF__eSettleTr__wPt_F__138BDA4A] DEFAULT ((0)) NOT NULL,
    [wPt_DeductRatio]          NUMERIC (12, 6) CONSTRAINT [DF__eSettleTr__wPt_D__147FFE83] DEFAULT ((0)) NOT NULL,
    [wPt_SettleCurrCode]       VARCHAR (3)     CONSTRAINT [DF__eSettleTr__wPt_S__157422BC] DEFAULT ('') NOT NULL,
    [wPt_ShareSettleAmount]    NUMERIC (18, 4) CONSTRAINT [DF__eSettleTr__wPt_S__166846F5] DEFAULT ((0)) NOT NULL,
    [wPt_NonShareSettleAmount] NUMERIC (18, 4) CONSTRAINT [DF__eSettleTr__wPt_N__175C6B2E] DEFAULT ((0)) NOT NULL,
    [wCC_ToAgentCodeIn]        VARCHAR (14)    CONSTRAINT [DF_eSettleTranInstantDtlSum_wCC_ToAgentCodeIn] DEFAULT ('') NOT NULL,
    [wCC_ToSettleCompNo]       INT             CONSTRAINT [DF_eSettleTranInstantDtlSum_wCC_ToSettleCompNo] DEFAULT ((0)) NOT NULL,
    [wCC_ToCurrCode]           VARCHAR (3)     CONSTRAINT [DF_eSettleTranInstantDtlSum_wCC_ToCurrCode] DEFAULT ('') NOT NULL,
    [wCC_ToAmount]             NUMERIC (18, 4) CONSTRAINT [DF_eSettleTranInstantDtlSum_wCC_ToAmount] DEFAULT ((0)) NOT NULL,
    [wCommOrg]                 NUMERIC (18, 4) CONSTRAINT [DF_eSettleTranInstantDtlSum_wCommOrg] DEFAULT ((0)) NOT NULL,
    [wCommRate]                NUMERIC (12, 6) CONSTRAINT [DF_eSettleTranInstantDtlSum_wCommRate] DEFAULT ((0)) NOT NULL,
    [wDrinkRate]               NUMERIC (12, 6) CONSTRAINT [DF_eSettleTranInstantDtlSum_wDrinkRate] DEFAULT ((0)) NOT NULL,
    [wRpt_Viet_HKD]            NUMERIC (18, 4) CONSTRAINT [DF_eSettleTranInstantDtlSum_wRpt_Viet_HKD] DEFAULT ((0)) NOT NULL,
    [wRpt_Viet_CNY]            NUMERIC (18, 4) CONSTRAINT [DF_eSettleTranInstantDtlSum_wRpt_Viet_HKD1] DEFAULT ((0)) NOT NULL,
    [wTelbSessionID]           BIGINT          NULL,
    [wFxRateChip]              NUMERIC (12, 6) CONSTRAINT [DF_eSettleTranInstantDtlSum_wFxRateChip] DEFAULT ((1)) NOT NULL,
    [wSettleCageCodeIn]        VARCHAR (14)    NULL,
    [wCC_ToSettleCageCodeIn]   VARCHAR (14)    NULL,
    CONSTRAINT [PK_eSettleTranInstantDtlSum] PRIMARY KEY CLUSTERED ([RowID] ASC) ON [PRIMARY]
);






















GO



GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'For TransferCenter''s Guid', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eSettleTranInstantDtlSum', @level2type = N'COLUMN', @level2name = N'wGuid';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'Commission To CompNo', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eSettleTranInstantDtlSum', @level2type = N'COLUMN', @level2name = N'wCC_ToSettleCompNo';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'Commission in ChipTran', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eSettleTranInstantDtlSum', @level2type = N'COLUMN', @level2name = N'wCC_ToCurrCode';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'Commission To Amount', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eSettleTranInstantDtlSum', @level2type = N'COLUMN', @level2name = N'wCC_ToAmount';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'Commission To AgentCodeIn', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eSettleTranInstantDtlSum', @level2type = N'COLUMN', @level2name = N'wCC_ToAgentCodeIn';


GO
CREATE NONCLUSTERED INDEX [idx_SettleTranNo_TranType]
    ON [dbo].[eSettleTranInstantDtlSum]([wSettleTranNo] ASC, [wTranType] ASC);


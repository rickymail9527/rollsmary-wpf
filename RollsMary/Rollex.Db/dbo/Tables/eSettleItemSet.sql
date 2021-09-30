CREATE TABLE [dbo].[eSettleItemSet] (
    [RowID]                  BIGINT          NOT NULL,
    [wItemSetCodeIn]         VARCHAR (14)    NOT NULL,
    [wCompNo]                INT             NOT NULL,
    [wPeriodCodeIn]          VARCHAR (14)    NOT NULL,
    [wChipCode]              VARCHAR (10)    CONSTRAINT [DF_eSettleItemSet_wChipCode] DEFAULT ('') NOT NULL,
    [wSettleType]            VARCHAR (10)    NOT NULL,
    [wType]                  VARCHAR (5)     NULL,
    [wAgentCodeIn]           VARCHAR (14)    NULL,
    [wCompCodeIn]            VARCHAR (10)    NULL,
    [wAgentCodeIn01]         VARCHAR (14)    NULL,
    [wAgentCodeIn02]         VARCHAR (14)    NULL,
    [wAgentCodeIn03]         VARCHAR (14)    NULL,
    [wAgentCodeIn04]         VARCHAR (14)    NULL,
    [wAgentCodeIn05]         VARCHAR (14)    NULL,
    [wAgentCodeIn06]         VARCHAR (14)    NULL,
    [wAgentCodeIn07]         VARCHAR (14)    NULL,
    [wAgentCodeIn08]         VARCHAR (14)    NULL,
    [wAgentCodeIn09]         VARCHAR (14)    NULL,
    [wAgentCodeIn10]         VARCHAR (14)    NULL,
    [wIntroducerCodeIn01]    VARCHAR (14)    NULL,
    [wIntroducerCodeIn02]    VARCHAR (14)    NULL,
    [wRollTypeCode]          VARCHAR (5)     NULL,
    [wCompCommRate]          NUMERIC (18, 4) NULL,
    [wCommRate01]            NUMERIC (18, 4) NULL,
    [wCommRate02]            NUMERIC (18, 4) NULL,
    [wCommRate03]            NUMERIC (18, 4) NULL,
    [wCommRate04]            NUMERIC (18, 4) NULL,
    [wCommRate05]            NUMERIC (18, 4) NULL,
    [wCommRate06]            NUMERIC (18, 4) NULL,
    [wCommRate07]            NUMERIC (18, 4) NULL,
    [wCommRate08]            NUMERIC (18, 4) NULL,
    [wCommRate09]            NUMERIC (18, 4) NULL,
    [wCommRate10]            NUMERIC (18, 4) NULL,
    [wIntroCommRate01]       NUMERIC (18, 4) NULL,
    [wIntroCommRate02]       NUMERIC (18, 4) NULL,
    [wCompDrinkRate]         NUMERIC (18, 4) NULL,
    [wDrinkRate01]           NUMERIC (18, 4) NULL,
    [wDrinkRate02]           NUMERIC (18, 4) NULL,
    [wDrinkRate03]           NUMERIC (18, 4) NULL,
    [wDrinkRate04]           NUMERIC (18, 4) NULL,
    [wDrinkRate05]           NUMERIC (18, 4) NULL,
    [wDrinkRate06]           NUMERIC (18, 4) NULL,
    [wDrinkRate07]           NUMERIC (18, 4) NULL,
    [wDrinkRate08]           NUMERIC (18, 4) NULL,
    [wDrinkRate09]           NUMERIC (18, 4) NULL,
    [wDrinkRate10]           NUMERIC (18, 4) NULL,
    [wIntroDrinkRate01]      NUMERIC (18, 4) NULL,
    [wIntroDrinkRate02]      NUMERIC (18, 4) NULL,
    [wStatus]                CHAR (1)        NULL,
    [wUpdBy]                 BIGINT          NOT NULL,
    [wUpdDt]                 DATETIME2 (7)   DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wDrinkToCashRate]       NUMERIC (18, 4) NULL,
    [wDrinkPeriod]           INT             CONSTRAINT [DF__eSettleIt__wDrin__7F841646] DEFAULT ((0)) NULL,
    [wDrinkStatus]           CHAR (1)        NULL,
    [wUpdBy_Drink]           BIGINT          NOT NULL,
    [wUpdDt_Drink]           DATETIME2 (7)   NOT NULL,
    [wEffectYearMth]         VARCHAR (6)     CONSTRAINT [DF__eSettleIt__wEffe__7E8FF20D] DEFAULT ('') NULL,
    [wExpireYearMth]         VARCHAR (6)     CONSTRAINT [DF__eSettleIt__wExpi__7D9BCDD4] DEFAULT ('') NULL,
    [wDrinkToCashRate_Share] NUMERIC (18, 4) CONSTRAINT [DF__eSettleIt__wDrin__2DFE42B6] DEFAULT ((0)) NULL,
    [wLineGrp]               NVARCHAR (10)   CONSTRAINT [DF__eSettleIt__wLine__7CA7A99B] DEFAULT ('') NULL,
    [wAgentLevel01]          INT             NULL,
    [wAgentLevel02]          INT             NULL,
    [wAgentLevel03]          INT             NULL,
    [wAgentLevel04]          INT             NULL,
    [wAgentLevel05]          INT             NULL,
    [wAgentLevel06]          INT             NULL,
    [wAgentLevel07]          INT             NULL,
    [wAgentLevel08]          INT             NULL,
    [wAgentLevel09]          INT             NULL,
    [wAgentLevel10]          INT             NULL,
    [wCurrCode]              VARCHAR (3)     NULL,
    [wFxRate]                NUMERIC (12, 6) NULL,
    [wSettleCurrCode]        VARCHAR (3)     NULL,
    [wRemark]                NVARCHAR (100)  NULL,
    [wPlayType]              VARCHAR (10)    NULL,
    [wCageCodeIn]            VARCHAR (14)    CONSTRAINT [DF_eSettleItemSet_wCageCodeIn] DEFAULT ('') NOT NULL,
    CONSTRAINT [PK__eSettleItemSetAll] PRIMARY KEY CLUSTERED ([RowID] ASC) ON [PRIMARY]
);
























GO



GO



GO



GO
CREATE NONCLUSTERED INDEX [PK_TypeComp]
    ON [dbo].[eSettleItemSet]([wType] ASC, [wCompNo] ASC);


GO
CREATE NONCLUSTERED INDEX [PK_RollTypeAgent]
    ON [dbo].[eSettleItemSet]([wAgentCodeIn] ASC, [wCompNo] ASC, [wRollTypeCode] ASC);


GO
CREATE NONCLUSTERED INDEX [PK_CompPeriodAgent]
    ON [dbo].[eSettleItemSet]([wCompNo] ASC, [wPeriodCodeIn] ASC, [wAgentCodeIn] ASC);


GO
CREATE NONCLUSTERED INDEX [PK_CompEffect]
    ON [dbo].[eSettleItemSet]([wCompNo] ASC, [wEffectYearMth] ASC, [wExpireYearMth] ASC, [wRollTypeCode] ASC, [wType] ASC);


GO

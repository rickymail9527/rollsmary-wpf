CREATE TABLE [dbo].[eFBPlayTranDtl] (
    [RowID]                   BIGINT          IDENTITY (1, 1) NOT NULL,
    [wFBPlayTranRID]          BIGINT          NOT NULL,
    [wSeqNo]                  INT             DEFAULT ((0)) NOT NULL,
    [wCompNo]                 INT             NOT NULL,
    [wCageCodeIn]             VARCHAR (14)    NOT NULL,
    [wCurDateTime]            DATETIME2 (7)   DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wDate]                   DATE            NOT NULL,
    [wShift]                  CHAR (1)        NOT NULL,
    [wGunterID]               VARCHAR (30)    NULL,
    [wPeriodCodeIn]           VARCHAR (14)    NULL,
    [wGameSite]               INT             NOT NULL,
    [wGameSiteTax]            NUMERIC (18, 4) DEFAULT ((0)) NOT NULL,
    [wAgentCodeIn]            VARCHAR (14)    NOT NULL,
    [wRollTranNo]             VARCHAR (14)    NOT NULL,
    [wCommType]               VARCHAR (5)     NOT NULL,
    [wCommRate]               NUMERIC (18, 4) NOT NULL,
    [wDrinkRate]              NUMERIC (18, 4) DEFAULT ((0)) NOT NULL,
    [wDiscountRebateRate]     NUMERIC (18, 4) DEFAULT ((0)) NOT NULL,
    [wTableName]              NVARCHAR (50)   DEFAULT ('') NOT NULL,
    [wPlayType]               VARCHAR (10)    NOT NULL,
    [wRemark]                 NVARCHAR (1000) NOT NULL,
    [wStatusPlace]            CHAR (1)        CONSTRAINT [DF__eFBPlayTr__wStat__3CA2FE76] DEFAULT ('') NOT NULL,
    [wStatusFBPlay]           VARCHAR (5)     DEFAULT ('') NOT NULL,
    [wStatusSMS]              CHAR (1)        CONSTRAINT [DF__eFBPlayTr__wStat__3E8B46E8] DEFAULT ('0') NOT NULL,
    [wCapitalType]            VARCHAR (15)    NULL,
    [wCapital]                NUMERIC (18, 4) NOT NULL,
    [wCapitalTemp]            NUMERIC (18, 4) DEFAULT ((0)) NULL,
    [wCapitalTempSMS]         NUMERIC (18, 4) DEFAULT ((0)) NULL,
    [wCapitalCurrCode]        VARCHAR (3)     NOT NULL,
    [wCapitalFxRate]          NUMERIC (12, 6) CONSTRAINT [DF__eFBPlayTr__wCapi__058EC7FB] DEFAULT ((1)) NOT NULL,
    [wCapitalFxRateDiv]       NUMERIC (12, 6) CONSTRAINT [DF__eFBPlayTr__wCapi__0682EC34] DEFAULT ((0)) NULL,
    [wCustAmount]             NUMERIC (18, 4) NULL,
    [wCustCurrCode]           VARCHAR (3)     CONSTRAINT [DF__eFBPlayTr__wCust__434FFC05] DEFAULT ('') NOT NULL,
    [wCustFxRate]             NUMERIC (12, 6) CONSTRAINT [DF__eFBPlayTr__wCust__086B34A6] DEFAULT ((1)) NOT NULL,
    [wCustFxRateDiv]          NUMERIC (12, 6) CONSTRAINT [DF__eFBPlayTr__wCust__095F58DF] DEFAULT ((0)) NULL,
    [wSettleCurrCode]         VARCHAR (3)     NULL,
    [wAmount]                 NUMERIC (18, 4) DEFAULT ((0)) NOT NULL,
    [wCapitalToCompFxRate]    NUMERIC (12, 6) CONSTRAINT [DF__eFBPlayTr__wCapi__0B47A151] DEFAULT ((1)) NULL,
    [wCapitalToCompFxRateDiv] NUMERIC (12, 6) CONSTRAINT [DF__eFBPlayTr__wCapi__0C3BC58A] DEFAULT ((1)) NULL,
    [wCustToCompFxRate]       NUMERIC (12, 6) CONSTRAINT [DF__eFBPlayTr__wCust__0D2FE9C3] DEFAULT ((1)) NULL,
    [wCustToCompFxRateDiv]    NUMERIC (12, 6) CONSTRAINT [DF__eFBPlayTr__wCust__0E240DFC] DEFAULT ((1)) NULL,
    [wRolling]                NUMERIC (18, 4) DEFAULT ((0)) NOT NULL,
    [wWinLoss]                NUMERIC (18, 4) DEFAULT ((0)) NOT NULL,
    [wSendAgentSMS]           CHAR (1)        CONSTRAINT [DF__eFBPlayTr__wSend__4CD9663F] DEFAULT ('N') NOT NULL,
    [wOpenBalance]            NUMERIC (18, 4) DEFAULT ((0)) NULL,
    [wOpenBalanceRemark]      NVARCHAR (500)  DEFAULT ('') NULL,
    [wStartBy]                BIGINT          NULL,
    [wEndBy]                  BIGINT          NULL,
    [wUpdBy]                  BIGINT          NOT NULL,
    [wUpdDt]                  DATETIME2 (7)   DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wGunterLogin]            VARCHAR (30)    CONSTRAINT [DF__eFBPlayTr__wGunt__4FB5D2EA] DEFAULT ('') NULL,
    [wGunterPassword]         VARCHAR (30)    CONSTRAINT [DF__eFBPlayTr__wGunt__50A9F723] DEFAULT ('') NULL,
    [wExternalAgentCodeName]  NVARCHAR (100)  DEFAULT ('') NULL,
    [wFollowStaff]            NVARCHAR (100)  DEFAULT ('') NULL,
    [wCapitalTempRemark]      NVARCHAR (100)  DEFAULT ('') NULL,
    [wMainDailySeqNo]         INT             DEFAULT ((0)) NULL,
    [wOnTableCapitalAmt]      NUMERIC (18, 4) NULL,
    [wExpense]                NUMERIC (18, 4) DEFAULT ((0)) NOT NULL,
    [wCashOut]                NUMERIC (18, 4) DEFAULT ((0)) NOT NULL,
    [wCreditDay]              NUMERIC (18, 4) DEFAULT ((0)) NOT NULL,
    [wAirTicketRebate]        NUMERIC (18, 4) DEFAULT ((0)) NOT NULL,
    [wCustType]               CHAR (1)        NULL,
    [wTableCheckOutAmt]       NUMERIC (18, 4) NULL,
    CONSTRAINT [PK_eFBPlayTranDtl] PRIMARY KEY CLUSTERED ([RowID] ASC)
);














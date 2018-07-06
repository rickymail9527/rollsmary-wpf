CREATE TABLE [dbo].[mAgentIOU] (
    [wAgentCodeIn]      VARCHAR (14)    NOT NULL,
    [wRefNo]            VARCHAR (15)    NOT NULL,
    [wCompNo]           INT             CONSTRAINT [DF__mAgentIOU__wComp__28E487DE] DEFAULT ((0)) NOT NULL,
    [wCageCodeIn]       VARCHAR (14)    CONSTRAINT [DF_mAgentIOU_wCageCodeIn] DEFAULT ('') NOT NULL,
    [wCurDateTime]      DATETIME2 (7)   NOT NULL,
    [wCheckOutDateTime] DATETIME2 (7)   NULL,
    [wCurrCode]         CHAR (3)        NOT NULL,
    [wFxRate]           NUMERIC (12, 6) CONSTRAINT [DF__mAgentIOU__wFxRa__29D8AC17] DEFAULT ((1)) NOT NULL,
    [wAmount]           NUMERIC (18, 4) CONSTRAINT [DF__mAgentIOU__wAmou__2ACCD050] DEFAULT ((0)) NOT NULL,
    [wAmountHKD]        NUMERIC (18, 4) CONSTRAINT [DF__mAgentIOU__wAmou__2BC0F489] DEFAULT ((0)) NOT NULL,
    [wTotSetAmt]        NUMERIC (18, 4) CONSTRAINT [DF__mAgentIOU__wTotS__2CB518C2] DEFAULT ((0)) NOT NULL,
    [wTotSetAmtHKD]     NUMERIC (18, 4) CONSTRAINT [DF__mAgentIOU__wTotS__2DA93CFB] DEFAULT ((0)) NOT NULL,
    [wOutstanding]      NUMERIC (18, 4) CONSTRAINT [DF__mAgentIOU__wOuts__2E9D6134] DEFAULT ((0)) NOT NULL,
    [wOutstandingHKD]   NUMERIC (18, 4) CONSTRAINT [DF__mAgentIOU__wOuts__2F91856D] DEFAULT ((0)) NOT NULL,
    [wMType]            VARCHAR (5)     NOT NULL,
    [wTranType]         VARCHAR (5)     NOT NULL,
    [wOverdue]          CHAR (1)        CONSTRAINT [DF__mAgentIOU__wOver__3085A9A6] DEFAULT ('N') NOT NULL,
    [wBadDebt]          CHAR (1)        CONSTRAINT [DF__mAgentIOU__wBadD__3179CDDF] DEFAULT ('N') NOT NULL,
    [wRefRID]           BIGINT          NOT NULL,
    [wLastSettleDt]     DATETIME2 (7)   NULL,
    [wCreditDay]        INT             CONSTRAINT [DF_mAgentIOU_wCreditDay] DEFAULT ((0)) NOT NULL,
    [wPenaltyRate]      NUMERIC (12, 6) CONSTRAINT [DF__mAgentIOU__wPena__33621651] DEFAULT ((0)) NOT NULL,
    [wFreezeAmt]        NUMERIC (18, 4) CONSTRAINT [DF__mAgentIOU__wFree__1D3DCB08] DEFAULT ((0)) NOT NULL,
    [wFreezeAmtHKD]     NUMERIC (18, 4) CONSTRAINT [DF__mAgentIOU__wFree__6B3C5B20] DEFAULT ((0)) NOT NULL,
    [wRollSource]       VARCHAR (15)    CONSTRAINT [DF_mAgentIOU_wRollSource] DEFAULT ('') NOT NULL,
    [wRateType]         CHAR (1)        CONSTRAINT [DF_mAgentIOU_wRateType] DEFAULT ('D') NOT NULL,
    [wMaxIOUHoldAmt]    NUMERIC (18, 4) CONSTRAINT [DF_mAgentIOU_wMaxIOUHoldAmt] DEFAULT ((0)) NOT NULL,
    CONSTRAINT [PK__mAgentIO__CA826B38526D75D2] PRIMARY KEY CLUSTERED ([wAgentCodeIn] ASC, [wRefNo] ASC) ON [PRIMARY]
);






















GO

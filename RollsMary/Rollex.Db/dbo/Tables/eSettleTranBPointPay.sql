CREATE TABLE [dbo].[eSettleTranBPointPay] (
    [RowID]            BIGINT          NOT NULL,
    [wCurDateTime]     DATETIME2 (7)   NOT NULL,
    [wYearMth]         VARCHAR (6)     CONSTRAINT [DF_eSettleTranBPointPay_wYearMth] DEFAULT ('') NOT NULL,
    [wFromAgentCodeIn] VARCHAR (14)    CONSTRAINT [DF_eSettleTranBPointPay_wFromAgentCodeIn] DEFAULT ('') NOT NULL,
    [wToAgentCodeIn]   VARCHAR (14)    CONSTRAINT [DF_eSettleTranBPointPay_wToAgentCodeIn] DEFAULT ('') NOT NULL,
    [wCurrCode]        VARCHAR (3)     CONSTRAINT [DF_eSettleTranBPointPay_wCurrCode] DEFAULT ('') NOT NULL,
    [wAmount]          NUMERIC (18, 4) CONSTRAINT [DF_eSettleTranBPointPay_wAmount] DEFAULT ((0)) NOT NULL,
    [wStatus]          CHAR (1)        CONSTRAINT [DF_eSettleTranBPointPay_wStatus] DEFAULT ('O') NOT NULL,
    [wIsVoid]          CHAR (1)        CONSTRAINT [DF_eSettleTranBPointPay_wIsVoid] DEFAULT ('N') NOT NULL,
    [wGuid]            VARCHAR (30)    CONSTRAINT [DF_eSettleTranBPointPay_wGuid] DEFAULT ('') NOT NULL,
    [wSettleTranNo]    VARCHAR (50)    CONSTRAINT [DF_eSettleTranBPointPay_wRefNo] DEFAULT ('') NOT NULL,
    [wUpdBy]           BIGINT          NOT NULL,
    [wUpdDt]           DATETIME2 (7)   NOT NULL,
    CONSTRAINT [PK_eSettleTranBPointPay] PRIMARY KEY CLUSTERED ([RowID] ASC)
);


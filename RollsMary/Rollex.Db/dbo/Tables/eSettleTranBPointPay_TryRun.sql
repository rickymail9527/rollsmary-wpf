CREATE TABLE [dbo].[eSettleTranBPointPay_TryRun] (
    [RowID]            BIGINT          NOT NULL,
    [wCurDateTime]     DATETIME2 (7)   NOT NULL,
    [wYearMth]         VARCHAR (6)     CONSTRAINT [DF_eSettleTranBPointPay_TryRun_wYearMth] DEFAULT ('') NOT NULL,
    [wFromAgentCodeIn] VARCHAR (14)    CONSTRAINT [DF_eSettleTranBPointPay_TryRun_wFromAgentCodeIn] DEFAULT ('') NOT NULL,
    [wToAgentCodeIn]   VARCHAR (14)    CONSTRAINT [DF_eSettleTranBPointPay_TryRun_wToAgentCodeIn] DEFAULT ('') NOT NULL,
    [wCurrCode]        VARCHAR (3)     CONSTRAINT [DF_eSettleTranBPointPay_TryRun_wCurrCode] DEFAULT ('') NOT NULL,
    [wAmount]          NUMERIC (18, 4) CONSTRAINT [DF_eSettleTranBPointPay_TryRun_wAmount] DEFAULT ((0)) NOT NULL,
    [wStatus]          CHAR (1)        CONSTRAINT [DF_eSettleTranBPointPay_TryRun_wStatus] DEFAULT ('O') NOT NULL,
    [wIsVoid]          CHAR (1)        CONSTRAINT [DF_eSettleTranBPointPay_TryRun_wIsVoid] DEFAULT ('N') NOT NULL,
    [wGuid]            VARCHAR (30)    CONSTRAINT [DF_eSettleTranBPointPay_TryRun_wGuid] DEFAULT ('') NOT NULL,
    [wSettleTranNo]    VARCHAR (50)    CONSTRAINT [DF_eSettleTranBPointPay_TryRun_wRefNo] DEFAULT ('') NOT NULL,
    [wUpdBy]           BIGINT          NOT NULL,
    [wUpdDt]           DATETIME2 (7)   NOT NULL,
    CONSTRAINT [PK_eSettleTranBPointPay_TryRun] PRIMARY KEY CLUSTERED ([RowID] ASC)
);


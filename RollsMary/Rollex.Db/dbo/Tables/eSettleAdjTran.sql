CREATE TABLE [dbo].[eSettleAdjTran] (
    [RowID]          BIGINT          NOT NULL,
    [wCompNo]        INT             CONSTRAINT [DF__eSettleAd__wComp__5C6CB6D7] DEFAULT ((0)) NOT NULL,
    [wCageCodeIn]    VARCHAR (14)    CONSTRAINT [DF__eSettleAd__wCage__5D60DB10] DEFAULT ('') NOT NULL,
    [wTranNo]        VARCHAR (14)    CONSTRAINT [DF__eSettleAd__wTran__5E54FF49] DEFAULT ('') NOT NULL,
    [wPeriodCodeIn]  VARCHAR (14)    NOT NULL,
    [wToCompNo]      INT             CONSTRAINT [DF__eSettleAd__wToCo__603D47BB] DEFAULT ((0)) NOT NULL,
    [wItemCode]      VARCHAR (15)    CONSTRAINT [DF__eSettleAd__wItem__61316BF4] DEFAULT ('') NOT NULL,
    [wFrAgentCodeIn] VARCHAR (14)    CONSTRAINT [DF__eSettleAd__wFrAg__6225902D] DEFAULT ('') NOT NULL,
    [wToAgentCodeIn] VARCHAR (14)    CONSTRAINT [DF__eSettleAd__wToAg__6319B466] DEFAULT ('') NOT NULL,
    [wCurrCode]      VARCHAR (3)     CONSTRAINT [DF__eSettleAd__wCurr__640DD89F] DEFAULT ('') NOT NULL,
    [wAmount]        NUMERIC (18, 4) NOT NULL,
    [wSettleTranNo]  VARCHAR (15)    CONSTRAINT [DF__eSettleAd__wSett__65F62111] DEFAULT ('') NOT NULL,
    [wUpdBy]         BIGINT          NULL,
    [wUpdDt]         DATETIME2 (7)   DEFAULT ([dbo].[fnUTC8Now]()) NULL,
    CONSTRAINT [PK__eSettleAdjTran__5B78929E] PRIMARY KEY CLUSTERED ([RowID] ASC) WITH (DATA_COMPRESSION = PAGE)
);
















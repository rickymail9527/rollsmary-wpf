CREATE TABLE [dbo].[eIOUBonus] (
    [RowID]              BIGINT          IDENTITY (1, 1) NOT NULL,
    [wRollTranNo]        VARCHAR (14)    NOT NULL,
    [wDiffAmt]           NUMERIC (18, 6) DEFAULT ((0)) NULL,
    [wHoldAgentCodeIn]   VARCHAR (14)    NULL,
    [wHoldDatetime]      DATETIME2 (7)   NULL,
    [wCompleteDatetime]  DATETIME2 (7)   NULL,
    [wCompleteYear]      VARCHAR (4)     NULL,
    [wCompleteMonth]     VARCHAR (2)     NULL,
    [wStatus]            CHAR (1)        CONSTRAINT [DF__eIOUBonus__wStat__60FF8F26] DEFAULT ('A') NULL,
    [wPartialPercentage] NUMERIC (5, 2)  DEFAULT ((0)) NULL,
    [wShareRolling]      NUMERIC (18, 4) CONSTRAINT [DF__eIOUBonus__wShar__0CFADF99] DEFAULT ((0)) NOT NULL,
    [wIOURolling]        NUMERIC (18, 4) CONSTRAINT [DF__eIOUBonus__wIOUR__0DEF03D2] DEFAULT ((0)) NOT NULL,
    [wCIOURolling]       NUMERIC (18, 4) CONSTRAINT [DF__eIOUBonus__wCIOU__0EE3280B] DEFAULT ((0)) NOT NULL,
    [wUpdBy]             BIGINT          NOT NULL,
    [wUpdDt]             DATETIME2 (7)   DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wCurrCode]          VARCHAR (3)     NULL,
    [wFxRate]            NUMERIC (12, 6) NULL,
    [wMIOURolling]       NUMERIC (18, 4) DEFAULT ((0)) NOT NULL,
    PRIMARY KEY CLUSTERED ([RowID] ASC) WITH (DATA_COMPRESSION = PAGE)
);


















GO
CREATE NONCLUSTERED INDEX [PI_eIOUBonus01]
    ON [dbo].[eIOUBonus]([wRollTranNo] ASC) WITH (DATA_COMPRESSION = PAGE);


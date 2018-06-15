CREATE TABLE [dbo].[mChipCurrencyPeriod] (
    [RowID]         BIGINT          NOT NULL,
    [wCompNo]       INT             DEFAULT ((0)) NOT NULL,
    [wCageCodeIn]   VARCHAR (14)    CONSTRAINT [DF___mChipCurr__wCageCodeIn] DEFAULT ('') NOT NULL,
    [wChipCode]     VARCHAR (10)    DEFAULT ('') NOT NULL,
    [wPeriodCodeIn] CHAR (14)       DEFAULT ('') NULL,
    [wFxRate]       NUMERIC (12, 6) DEFAULT ((0)) NULL,
    [wToCurrCode]   VARCHAR (3)     NULL,
    [wYearMth]      CHAR (6)        NULL,
    [wUpdBy]        BIGINT          NULL,
    [wUpdDt]        DATETIME2 (7)   DEFAULT ([dbo].[fnUTC8Now]()) NULL,
    CONSTRAINT [PK__mChipCurrencyPeriod__4D94879B] PRIMARY KEY CLUSTERED ([RowID] ASC)
);










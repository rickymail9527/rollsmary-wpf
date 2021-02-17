CREATE TABLE [dbo].[mChipCurrencyPeriod]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL CONSTRAINT [DF__mChipCurr__wComp__0822B291] DEFAULT ((0)),
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF___mChipCurr__wCageCodeIn] DEFAULT (''),
[wChipCode] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mChipCurr__wChip__0A0AFB03] DEFAULT (''),
[wPeriodCodeIn] [char] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__mChipCurr__wPeri__0AFF1F3C] DEFAULT (''),
[wFxRate] [numeric] (12, 6) NULL CONSTRAINT [DF__mChipCurr__wFxRa__0BF34375] DEFAULT ((0)),
[wToCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wYearMth] [char] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wUpdBy] [bigint] NULL,
[wUpdDt] [datetime2] NULL CONSTRAINT [DF__mChipCurr__wUpdD__0CE767AE] DEFAULT ([dbo].[fnUTC8Now]())
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mChipCurrencyPeriod] ADD CONSTRAINT [PK__mChipCurrencyPeriod__4D94879B] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

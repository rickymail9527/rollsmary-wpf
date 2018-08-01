CREATE TABLE [dbo].[mChipCurrencyPeriod]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL CONSTRAINT [DF__mChipCurr__wComp__3F073C79] DEFAULT ((0)),
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF___mChipCurr__wCageCodeIn] DEFAULT (''),
[wChipCode] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mChipCurr__wChip__40EF84EB] DEFAULT (''),
[wPeriodCodeIn] [char] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__mChipCurr__wPeri__41E3A924] DEFAULT (''),
[wFxRate] [numeric] (12, 6) NULL CONSTRAINT [DF__mChipCurr__wFxRa__42D7CD5D] DEFAULT ((0)),
[wToCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wYearMth] [char] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wUpdBy] [bigint] NULL,
[wUpdDt] [datetime2] NULL CONSTRAINT [DF__mChipCurr__wUpdD__43CBF196] DEFAULT ([dbo].[fnUTC8Now]())
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[mChipCurrencyPeriod] ADD CONSTRAINT [PK__mChipCurrencyPeriod__4D94879B] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO

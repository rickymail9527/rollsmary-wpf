CREATE TABLE [dbo].[eChipTranCalDtlForInt]
(
[RowID] [bigint] NOT NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCompNo] [int] NOT NULL,
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wStoreCashChip] [numeric] (18, 6) NOT NULL,
[wStoreCashChipSettle] [numeric] (18, 6) NOT NULL,
[wStoreCashChipOutstanding] [numeric] (18, 6) NOT NULL,
[wRefRID] [bigint] NOT NULL,
[wHoldChipCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wHoldChipAmt] [numeric] (18, 6) NOT NULL,
[wFxRateDivide] [numeric] (12, 6) NOT NULL,
[wGuid] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wPriority] [int] NOT NULL,
[wSeqNo] [int] NOT NULL
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[eChipTranCalDtlForInt] ADD CONSTRAINT [PK_eChipTranCalDtlForInt] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO

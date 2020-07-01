CREATE TABLE [dbo].[eChipTranCalForInt]
(
[RowID] [bigint] NOT NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCompNo] [int] NOT NULL,
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wStoreCashChip] [numeric] (18, 6) NOT NULL,
[wStoreCashChipOutstanding] [numeric] (18, 6) NOT NULL,
[wHoldChipAmt] [numeric] (18, 6) NOT NULL,
[wGuid] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[eChipTranCalForInt] ADD CONSTRAINT [PK_eChipTranCalForInt] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO

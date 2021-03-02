CREATE TABLE [dbo].[eChipIntTmpCalDtl]
(
[RowID] [bigint] NOT NULL,
[wYear] [varchar] (4) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wMonth] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wFxRateDivide] [numeric] (12, 6) NOT NULL,
[wSeqNo] [int] NOT NULL,
[wInterest] [numeric] (18, 4) NOT NULL,
[wInterestSettle] [numeric] (18, 4) NOT NULL,
[wOutstandingInterest] [numeric] (18, 4) NOT NULL,
[wNormInterest] [numeric] (18, 4) NOT NULL,
[wNormInterestSettle] [numeric] (18, 4) NOT NULL,
[wOutstandingNormInterest] [numeric] (18, 4) NOT NULL,
[wHandlingFee] [numeric] (18, 4) NOT NULL
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[eChipIntTmpCalDtl] ADD CONSTRAINT [PK_eChipIntTmpCalDtl] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO

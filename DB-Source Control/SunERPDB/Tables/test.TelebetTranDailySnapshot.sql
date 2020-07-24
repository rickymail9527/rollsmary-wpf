CREATE TABLE [test].[TelebetTranDailySnapshot]
(
[AdmissionID] [bigint] NOT NULL,
[CompNo] [int] NOT NULL,
[CageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[HasSeat] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[CrtTimestamp] [datetime2] NOT NULL DEFAULT ([dbo].[fnUTC8Now]()),
[PitDate] [date] NOT NULL,
[PitYear] [varchar] (4) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[PitMonth] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[FundInTotal] [numeric] (18, 4) NOT NULL DEFAULT ((0)),
[FundIn] [numeric] (18, 4) NOT NULL DEFAULT ((0)),
[WithdrawalCapital] [numeric] (18, 4) NOT NULL DEFAULT ((0)),
[WithdrawalWin] [numeric] (18, 4) NOT NULL DEFAULT ((0)),
[RollingTotal] [numeric] (18, 4) NOT NULL DEFAULT ((0)),
[Rolling] [numeric] (18, 4) NOT NULL DEFAULT ((0)),
[WinLossTotal] [numeric] (18, 4) NOT NULL DEFAULT ((0)),
[WinLoss] [numeric] (18, 4) NOT NULL DEFAULT ((0)),
[TableCheckOutAmt] [numeric] (18, 4) NOT NULL DEFAULT ((0)),
[BetTotal] [numeric] (18, 4) NOT NULL DEFAULT ((0)),
[Bet] [numeric] (18, 4) NOT NULL DEFAULT ((0)),
[Tips] [numeric] (18, 4) NOT NULL DEFAULT ((0))
)
GO
ALTER TABLE [test].[TelebetTranDailySnapshot] ADD PRIMARY KEY CLUSTERED  ([AdmissionID], [CageCodeIn], [PitDate], [HasSeat])
GO

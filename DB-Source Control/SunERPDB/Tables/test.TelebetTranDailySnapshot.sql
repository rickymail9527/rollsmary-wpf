CREATE TABLE [test].[TelebetTranDailySnapshot]
(
[AdmissionID] [bigint] NOT NULL,
[CompNo] [int] NOT NULL,
[CageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[HasSeat] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[CrtTimestamp] [datetime2] NOT NULL CONSTRAINT [DF__TelebetTr__CrtTi__30E405AB] DEFAULT ([dbo].[fnUTC8Now]()),
[PitDate] [date] NOT NULL,
[PitYear] [varchar] (4) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[PitMonth] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[FundInTotal] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__TelebetTr__FundI__31D829E4] DEFAULT ((0)),
[FundIn] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__TelebetTr__FundI__32CC4E1D] DEFAULT ((0)),
[WithdrawalCapital] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__TelebetTr__Withd__33C07256] DEFAULT ((0)),
[WithdrawalWin] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__TelebetTr__Withd__34B4968F] DEFAULT ((0)),
[RollingTotal] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__TelebetTr__Rolli__35A8BAC8] DEFAULT ((0)),
[Rolling] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__TelebetTr__Rolli__369CDF01] DEFAULT ((0)),
[WinLossTotal] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__TelebetTr__WinLo__3791033A] DEFAULT ((0)),
[WinLoss] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__TelebetTr__WinLo__38852773] DEFAULT ((0)),
[TableCheckOutAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__TelebetTr__Table__39794BAC] DEFAULT ((0)),
[BetTotal] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__TelebetTr__BetTo__3A6D6FE5] DEFAULT ((0)),
[Bet] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__TelebetTran__Bet__3B61941E] DEFAULT ((0)),
[Tips] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__TelebetTra__Tips__3C55B857] DEFAULT ((0))
) ON [OLTP_DFG]
GO
ALTER TABLE [test].[TelebetTranDailySnapshot] ADD CONSTRAINT [PK__TelebetT__93431079DB02E226] PRIMARY KEY CLUSTERED  ([AdmissionID], [CageCodeIn], [PitDate], [HasSeat]) ON [OLTP_DFG]
GO

CREATE TABLE [dbo].[CashLoanSolution]
(
[RowID] [bigint] NOT NULL,
[RefNo] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[CrtTimestamp] [datetime2] NOT NULL CONSTRAINT [DF_CashLoanSolution_CrtTimestamp] DEFAULT ([dbo].[fnUTC8Now]()),
[StartDate] [date] NOT NULL CONSTRAINT [DF_CashLoanSolution_StartDate] DEFAULT ([dbo].[fnUTC8Now]()),
[EndDate] [date] NOT NULL CONSTRAINT [DF_CashLoanSolution_EndDate] DEFAULT ([dbo].[fnUTC8Now]()),
[Solution] [nvarchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CashLoanSolution_Solution] DEFAULT (''),
[Postpone] [int] NOT NULL CONSTRAINT [DF_CashLoanSolution_Postpone] DEFAULT ((0)),
[SolutionExpDate] [date] NOT NULL CONSTRAINT [DF_CashLoanSolution_SolutionExpDate] DEFAULT ([dbo].[fnUTC8Now]()),
[SolutionStatus] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CashLoanSolution_SolutionStatus] DEFAULT (''),
[TargetRtnAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_CashLoanSolution_TargetRtnAmt] DEFAULT ((0)),
[TargetPenaltyRtnAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_CashLoanSolution_TargetPenaltyRtnAmt] DEFAULT ((0)),
[OverdueAmt] [numeric] (22, 4) NOT NULL CONSTRAINT [DF_CashLoanSolution_OverdueAmt] DEFAULT ((0)),
[RealRtnAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_CashLoanSolution_RealRtnAmt] DEFAULT ((0)),
[RealPenaltyRtnAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_CashLoanSolution_RealPenaltyRtnAmt] DEFAULT ((0)),
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CashLoanSolution_RecStatus] DEFAULT ('A'),
[ReturnType] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CashLoanSolution_ReturnType] DEFAULT (''),
[TotalRtnAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_CashLoanSolution_TotalRtnAmt] DEFAULT ((0)),
[CurrPeriod] [int] NOT NULL CONSTRAINT [DF_CashLoanSolution_CurrPeriod] DEFAULT ((0)),
[TotalPeriod] [int] NOT NULL CONSTRAINT [DF_CashLoanSolution_TotalPeriod] DEFAULT ((0)),
[UpdBy] [bigint] NOT NULL CONSTRAINT [DF_CashLoanSolution_UpdBy] DEFAULT ((1000000000)),
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF_CashLoanSolution_UpdDT] DEFAULT ([dbo].[fnUTC8Now]())
)
GO
ALTER TABLE [dbo].[CashLoanSolution] ADD CONSTRAINT [PK_CashLoanSolution] PRIMARY KEY CLUSTERED  ([RowID])
GO

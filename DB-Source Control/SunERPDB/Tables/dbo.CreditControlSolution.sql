CREATE TABLE [dbo].[CreditControlSolution]
(
[RowID] [bigint] NOT NULL CONSTRAINT [DF_CreditControlSolution_RowID] DEFAULT ((0)),
[CompNo] [int] NOT NULL CONSTRAINT [DF_CreditControlSolution_CompNo] DEFAULT ((0)),
[CageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[CrtTimestamp] [datetime2] NOT NULL CONSTRAINT [DF_CreditControlSolution_CrtTimestamp] DEFAULT ([dbo].[fnUTC8Now]()),
[AgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CreditControlSolution_AgentCodeIn] DEFAULT (''),
[StartDate] [date] NOT NULL CONSTRAINT [DF_CreditControlSolution_StartDate] DEFAULT ([dbo].[fnUTC8Now]()),
[EndDate] [date] NOT NULL CONSTRAINT [DF_CreditControlSolution_EndDate] DEFAULT ([dbo].[fnUTC8Now]()),
[Solution] [nvarchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CreditControlSolution_Solution] DEFAULT (''),
[Postpone] [int] NOT NULL CONSTRAINT [DF_CreditControlSolution_Postpone] DEFAULT ((0)),
[SolutionExpDate] [date] NOT NULL CONSTRAINT [DF_CreditControlSolution_SolutionExpDate] DEFAULT ([dbo].[fnUTC8Now]()),
[SolutionStatus] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CreditControlSolution_SolutionStatus] DEFAULT (''),
[TargetRtnAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_CreditControlSolution_TargetRtnAmt] DEFAULT ((0)),
[TargetPenaltyRtnAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_CreditControlSolution_TargetPenaltyRtnAmt] DEFAULT ((0)),
[OverdueAmt] [numeric] (22, 4) NOT NULL CONSTRAINT [DF_CreditControlSolution_OverdueAmt] DEFAULT ((0)),
[RealRtnAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_CreditControlSolution_RealRtnAmt] DEFAULT ((0)),
[RealPenaltyRtnAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_CreditControlSolution_RealPenaltyRtnAmt] DEFAULT ((0)),
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CreditControlSolution_RecStatus] DEFAULT ('A'),
[ReturnType] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CreditControlSolution_ReturnType] DEFAULT (''),
[TotalRtnAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_CreditControlSolution_TotalRtnAmt] DEFAULT ((0)),
[CurrPeriod] [int] NOT NULL CONSTRAINT [DF_CreditControlSolution_CurrPeriod] DEFAULT ((0)),
[TotalPeriod] [int] NOT NULL CONSTRAINT [DF_CreditControlSolution_] DEFAULT ((0)),
[UpdBy] [bigint] NOT NULL CONSTRAINT [DF_CreditControlSolution_UpdBy] DEFAULT ((0)),
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF_CreditControlSolution_UpdDT] DEFAULT ([dbo].[fnUTC8Now]())
)
GO
ALTER TABLE [dbo].[CreditControlSolution] ADD CONSTRAINT [PK_CreditControlSolution] PRIMARY KEY CLUSTERED  ([RowID])
GO
CREATE NONCLUSTERED INDEX [CreditControlSolution_idx01] ON [dbo].[CreditControlSolution] ([AgentCodeIn]) INCLUDE ([CrtTimestamp], [RecStatus], [RowID])
GO

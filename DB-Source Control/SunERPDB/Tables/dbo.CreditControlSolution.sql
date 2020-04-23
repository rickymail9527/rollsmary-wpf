CREATE TABLE [dbo].[CreditControlSolution]
(
[RowID] [bigint] NOT NULL CONSTRAINT [DF_CreditControlSolution_RowID] DEFAULT ((0)),
[CompNo] [int] NOT NULL CONSTRAINT [DF_CreditControlSolution_CompNo] DEFAULT ((0)),
[CageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[CrtTimestamp] [datetime2] NOT NULL CONSTRAINT [DF_CreditControlSolution_CrtTimestamp] DEFAULT ([dbo].[fnUTC8Now]()),
[AgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CreditControlSolution_AgentCodeIn] DEFAULT (''),
[Solution] [nvarchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CreditControlSolution_Solution] DEFAULT (''),
[SolutionExpDate] [date] NOT NULL CONSTRAINT [DF_CreditControlSolution_SolutionExpDate] DEFAULT ([dbo].[fnUTC8Now]()),
[SolutionStatus] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CreditControlSolution_SolutionStatus] DEFAULT (''),
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CreditControlSolution_RecStatus] DEFAULT ('A'),
[UpdBy] [bigint] NOT NULL CONSTRAINT [DF_CreditControlSolution_UpdBy] DEFAULT ((0)),
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF_CreditControlSolution_UpdDT] DEFAULT ([dbo].[fnUTC8Now]()),
[StartDate] [date] NOT NULL CONSTRAINT [DF_CreditControlSolution_StartDate] DEFAULT ([dbo].[fnUTC8Now]()),
[EndDate] [date] NOT NULL CONSTRAINT [DF_CreditControlSolution_EndDate] DEFAULT ([dbo].[fnUTC8Now]()),
[Postpone] [int] NOT NULL CONSTRAINT [DF_CreditControlSolution_Postpone] DEFAULT ((0)),
[TargetRtnAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_CreditControlSolution_TargetRtnAmt] DEFAULT ((0)),
[TargetPenaltyRtnAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_CreditControlSolution_TargetPenaltyRtnAmt] DEFAULT ((0)),
[OverdueAmt] [numeric] (22, 4) NOT NULL CONSTRAINT [DF_CreditControlSolution_OverdueAmt] DEFAULT ((0)),
[RealRtnAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_CreditControlSolution_RealRtnAmt] DEFAULT ((0)),
[RealPenaltyRtnAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_CreditControlSolution_RealPenaltyRtnAmt] DEFAULT ((0))
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[CreditControlSolution] ADD CONSTRAINT [PK_CreditControlSolution] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

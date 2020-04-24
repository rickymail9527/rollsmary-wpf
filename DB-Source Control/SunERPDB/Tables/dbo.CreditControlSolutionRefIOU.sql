CREATE TABLE [dbo].[CreditControlSolutionRefIOU]
(
[RowID] [bigint] NOT NULL CONSTRAINT [DF_CreditControlSolutionRefIOU_RowID] DEFAULT ((0)),
[SolutionRID] [bigint] NOT NULL CONSTRAINT [DF_CreditControlSolutionRefIOU_SolutionRID] DEFAULT ((0)),
[IOURefNo] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CreditControlSolutionRefIOU_IOURefNo] DEFAULT ('')
) ON [OLTP_DFG]
GO

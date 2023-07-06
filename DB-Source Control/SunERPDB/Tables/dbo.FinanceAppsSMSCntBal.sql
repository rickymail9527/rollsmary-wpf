CREATE TABLE [dbo].[FinanceAppsSMSCntBal]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[DialCode] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tel] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS MASKED WITH (FUNCTION = 'partial(1, "X", 0)') NULL,
[AgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[CompNo] [int] NULL,
[TotUnreadCnt] [int] NULL
)
GO
ALTER TABLE [dbo].[FinanceAppsSMSCntBal] ADD PRIMARY KEY CLUSTERED ([RowID])
GO

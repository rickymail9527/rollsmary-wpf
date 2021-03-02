CREATE TABLE [dbo].[FinanceAppsSMSCntBal]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[DialCode] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tel] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[AgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[CompNo] [int] NULL,
[TotUnreadCnt] [int] NULL
)
GO
ALTER TABLE [dbo].[FinanceAppsSMSCntBal] ADD CONSTRAINT [PK__FinanceA__FFEE745169020186] PRIMARY KEY CLUSTERED  ([RowID])
GO

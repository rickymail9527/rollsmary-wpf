CREATE TABLE [dbo].[FinanceAppsSMS]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[DialCode] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tel] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[AgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[CompNo] [int] NULL,
[CrtTimestamp] [datetime2] NULL,
[MessageId] [bigint] NULL,
[SMSType] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[IsReaded] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Acknowledge] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[ReadDT] [datetime2] NULL,
[AcknowledgeDT] [datetime2] NULL
)
GO
ALTER TABLE [dbo].[FinanceAppsSMS] ADD CONSTRAINT [PK__FinanceA__FFEE745132691E01] PRIMARY KEY CLUSTERED  ([RowID])
GO

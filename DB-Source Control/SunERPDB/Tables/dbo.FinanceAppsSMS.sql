CREATE TABLE [dbo].[FinanceAppsSMS]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[DialCode] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tel] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS MASKED WITH (FUNCTION = 'partial(1, "X", 0)') NULL,
[AgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[CompNo] [int] NULL,
[CrtTimestamp] [datetime2] NULL,
[MessageId] [bigint] NULL,
[SMSType] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[IsReaded] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Acknowledge] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[ReadDT] [datetime2] NULL,
[AcknowledgeDT] [datetime2] NULL,
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF_FinanceAppsSMS_UpdDT] DEFAULT ([dbo].[fnUTC8Now]())
)
GO
ALTER TABLE [dbo].[FinanceAppsSMS] ADD CONSTRAINT [PK__FinanceA__FFEE745132691E01] PRIMARY KEY CLUSTERED ([RowID])
GO
CREATE NONCLUSTERED INDEX [PI_FinanceAppsSMS_01] ON [dbo].[FinanceAppsSMS] ([DialCode], [Tel]) INCLUDE ([IsReaded], [MessageId], [SMSType])
GO

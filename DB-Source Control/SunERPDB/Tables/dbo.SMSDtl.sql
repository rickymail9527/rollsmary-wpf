CREATE TABLE [dbo].[SMSDtl]
(
[RowID] [bigint] NOT NULL,
[RefRowID] [bigint] NOT NULL,
[AgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tel] [varchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__SMSDtl__Tel__3A84152C] DEFAULT (''),
[SendDateTime] [datetime2] NULL CONSTRAINT [DF__SMSDtl__SendDate__1837881B] DEFAULT ([dbo].[fnUTC8Now]()),
[RecStatus] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[TranID] [varchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[ReportDateTime] [datetime2] NULL,
[DoneDateTime] [datetime2] NULL,
[Lang] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__SMSDtl__Lang__5132705A] DEFAULT (''),
[SeqNo] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[AppsID] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[AppsStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[AppReadStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[SendSMS] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__SMSDtl__SendSM__5DF90549] DEFAULT (''),
[SMSProvider] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Archive] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__SMSDtl__Archive__1B13F4C6] DEFAULT ('N')
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[SMSDtl] ADD CONSTRAINT [PK__SMSDtl__171946B0] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [PI_SMSDtl01] ON [dbo].[SMSDtl] ([Tel], [SendSMS]) INCLUDE ([AgentCodeIn], [Lang], [RefRowID], [SendDateTime], [SMSProvider]) ON [OLTP_IFG]
GO

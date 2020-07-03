CREATE TABLE [dbo].[SMSMessage]
(
[RowID] [bigint] NOT NULL,
[RefRowID] [bigint] NOT NULL,
[Lang] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL DEFAULT (''),
[Message] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[Archive] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL DEFAULT ('N')
)
GO
ALTER TABLE [dbo].[SMSMessage] ADD CONSTRAINT [PK_SMSMessage_1] PRIMARY KEY NONCLUSTERED  ([RowID])
GO
CREATE NONCLUSTERED INDEX [PI_SMSMessage01] ON [dbo].[SMSMessage] ([RefRowID], [Lang])
GO
CREATE NONCLUSTERED INDEX [PI_SMSMessage02] ON [dbo].[SMSMessage] ([RefRowID], [Lang]) INCLUDE ([Message])
GO

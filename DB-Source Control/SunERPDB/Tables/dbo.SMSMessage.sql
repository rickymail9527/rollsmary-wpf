CREATE TABLE [dbo].[SMSMessage]
(
[RowID] [bigint] NOT NULL,
[RefRowID] [bigint] NOT NULL,
[Lang] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__SMSMessage__Lang__04859529] DEFAULT (''),
[Message] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[Archive] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__SMSMessag__Archi__0579B962] DEFAULT ('N')
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[SMSMessage] ADD CONSTRAINT [PK_SMSMessage_1] PRIMARY KEY NONCLUSTERED  ([RowID]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_SMSMessage01] ON [dbo].[SMSMessage] ([RefRowID], [Lang]) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_SMSMessage02] ON [dbo].[SMSMessage] ([RefRowID], [Lang]) INCLUDE ([Message]) ON [OLTP_DFG]
GO

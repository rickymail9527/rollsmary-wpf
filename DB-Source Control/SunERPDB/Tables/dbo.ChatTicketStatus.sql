CREATE TABLE [dbo].[ChatTicketStatus]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[ChatTicketRID] [bigint] NOT NULL,
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[TicketStatus] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[CrtTimestamp] [datetime2] NOT NULL,
[UpdBy] [bigint] NOT NULL,
[UpdDT] [datetime2] NOT NULL
)
GO
ALTER TABLE [dbo].[ChatTicketStatus] ADD CONSTRAINT [PK_ChatTicketStatus] PRIMARY KEY CLUSTERED ([RowID])
GO

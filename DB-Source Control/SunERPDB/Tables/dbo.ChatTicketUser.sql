CREATE TABLE [dbo].[ChatTicketUser]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[ChatTicketRID] [bigint] NOT NULL,
[TickUserStatus] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[UserRID] [bigint] NOT NULL,
[StartChatTicketUserRID] [bigint] NOT NULL,
[CrtTimestamp] [datetime2] NOT NULL,
[UpdBy] [bigint] NOT NULL,
[UpdDT] [datetime2] NOT NULL
)
GO
ALTER TABLE [dbo].[ChatTicketUser] ADD CONSTRAINT [PK_ChatTicketUser] PRIMARY KEY CLUSTERED ([RowID])
GO

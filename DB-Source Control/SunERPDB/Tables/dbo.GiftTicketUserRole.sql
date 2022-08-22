CREATE TABLE [dbo].[GiftTicketUserRole]
(
[RowID] [bigint] NOT NULL,
[GiftTicketRID] [bigint] NOT NULL,
[UserRole] [varchar] (20) NOT NULL,
[RecStatus] [char] (1) NOT NULL,
[CrtTimestamp] [datetime2] NOT NULL,
[CrtBy] [bigint] NOT NULL,
[UpdDT] [datetime2] NOT NULL,
[UpdBy] [bigint] NOT NULL
)
GO
ALTER TABLE [dbo].[GiftTicketUserRole] ADD PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

CREATE TABLE [dbo].[GiftTicketAcctTypeRule]
(
[RowID] [bigint] NOT NULL,
[GiftTicketRID] [bigint] NOT NULL,
[AccountType] [varchar] (20) NOT NULL,
[IssueType] [varchar] (20) NOT NULL,
[IssueRule] [varchar] (20) NOT NULL,
[ReserveRule] [varchar] (20) NOT NULL,
[Qty] [int] NOT NULL,
[RecStatus] [char] (1) NOT NULL,
[CrtTimestamp] [datetime2] NOT NULL,
[CrtBy] [bigint] NOT NULL,
[UpdDT] [datetime2] NOT NULL,
[UpdBy] [bigint] NOT NULL,
[IsUnlimited] [bit] NOT NULL DEFAULT ((0))
)
GO
ALTER TABLE [dbo].[GiftTicketAcctTypeRule] ADD PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
CREATE UNIQUE NONCLUSTERED INDEX [UI_GiftTicketAcctTypeRule_1] ON [dbo].[GiftTicketAcctTypeRule] ([GiftTicketRID], [AccountType], [IssueType], [RecStatus]) WHERE ([RecStatus]='A') ON [OLTP_IFG]
GO

CREATE TABLE [dbo].[GiftSummary]
(
[RowID] [bigint] NOT NULL,
[AgentCodeIn] [varchar] (14) NOT NULL,
[GiftTicketRID] [bigint] NOT NULL,
[GiftTicketAcctType] [varchar] (20) NULL,
[CategoryCode] [varchar] (50) NOT NULL,
[TicketIssueType] [nvarchar] (50) NOT NULL,
[IssuedAccountType] [varchar] (10) NOT NULL,
[IsUnlimited] [bit] NOT NULL CONSTRAINT [DF__GiftSumma__IsUnl__16091F99] DEFAULT ((0)),
[Qty] [int] NOT NULL,
[OnHoldQty] [int] NOT NULL,
[UsedQty] [int] NOT NULL,
[AcquiredSource] [varchar] (20) NOT NULL,
[EffectiveDT] [datetime2] NULL,
[ExpiryDT] [datetime2] NULL,
[RecStatus] [char] (1) NOT NULL,
[CrtTimestamp] [datetime2] NOT NULL,
[CrtBy] [bigint] NOT NULL,
[UpdDT] [datetime2] NOT NULL,
[UpdBy] [bigint] NOT NULL,
[CancelledQty] [int] NOT NULL,
[DeletedQty] [int] NOT NULL,
[RemainingQty] AS (((([Qty]-[OnHoldQty])-[UsedQty])-[CancelledQty])-[DeletedQty]) PERSISTED,
[GiftSummaryNo] [varchar] (50) NOT NULL,
[SummaryStatus] [varchar] (200) NOT NULL
)
GO
ALTER TABLE [dbo].[GiftSummary] ADD CONSTRAINT [PK__GiftSumm__FFEE7451F8D604F0] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [UI_GiftSummary_3] ON [dbo].[GiftSummary] ([AgentCodeIn]) ON [OLTP_IFG]
GO
CREATE UNIQUE NONCLUSTERED INDEX [UI_GiftSummary_1] ON [dbo].[GiftSummary] ([AgentCodeIn], [GiftTicketRID], [GiftTicketAcctType], [TicketIssueType], [IssuedAccountType], [EffectiveDT], [ExpiryDT]) WHERE ([RecStatus]='A') ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [NI_GiftSummary_4] ON [dbo].[GiftSummary] ([OnHoldQty], [UsedQty], [CancelledQty], [DeletedQty]) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [UI_GiftSummary_2] ON [dbo].[GiftSummary] ([SummaryStatus]) ON [OLTP_IFG]
GO
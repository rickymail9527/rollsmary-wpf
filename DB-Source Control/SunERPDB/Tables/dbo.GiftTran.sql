CREATE TABLE [dbo].[GiftTran]
(
[RowID] [bigint] NOT NULL,
[AgentCodeIn] [varchar] (14) NOT NULL,
[GiftTicketRID] [bigint] NOT NULL,
[GiftStatus] [varchar] (20) NOT NULL,
[FollowedBy] [bigint] NOT NULL,
[FollowedDT] [datetime2] NULL,
[RecStatus] [char] (1) NOT NULL,
[CrtTimestamp] [datetime2] NOT NULL,
[CrtBy] [bigint] NOT NULL,
[UpdDT] [datetime2] NOT NULL,
[UpdBy] [bigint] NOT NULL,
[GiftSummaryRID] [bigint] NOT NULL,
[FollowedRemark] [nvarchar] (max) NOT NULL DEFAULT (''),
[GiftTranNo] [varchar] (50) NOT NULL
)
GO
ALTER TABLE [dbo].[GiftTran] ADD PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

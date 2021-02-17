CREATE TABLE [dbo].[GiftAgentAccountType]
(
[AgentCodeIn] [varchar] (14) NOT NULL,
[LatestAgentAccountTypeTranRID] [bigint] NOT NULL,
[LatestAgentAccountTypeTranUpdDT] [datetime2] NOT NULL,
[LatestMonthlyAccountType] [varchar] (20) NOT NULL,
[LatestMonthlyUpdDT] [datetime2] NOT NULL,
[RecStatus] [char] (1) NOT NULL,
[CrtTimestamp] [datetime2] NOT NULL,
[CrtBy] [bigint] NOT NULL,
[UpdDT] [datetime2] NOT NULL,
[UpdBy] [bigint] NOT NULL,
[ReserveDT] [datetime2] NOT NULL
)
GO
ALTER TABLE [dbo].[GiftAgentAccountType] ADD CONSTRAINT [PK_GiftAgentAccountType] PRIMARY KEY CLUSTERED  ([AgentCodeIn]) ON [OLTP_DFG]
GO

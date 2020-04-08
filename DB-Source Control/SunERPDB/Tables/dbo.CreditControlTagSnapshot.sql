CREATE TABLE [dbo].[CreditControlTagSnapshot]
(
[TagDate] [date] NOT NULL,
[FunctionFilterRid] [bigint] NOT NULL,
[AgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[CrtTimestamp] [datetime2] NOT NULL CONSTRAINT [DF__CreditCon__CrtTi__662D8D40] DEFAULT ([dbo].[fnUTC8Now]())
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[CreditControlTagSnapshot] ADD CONSTRAINT [CreditControlTagSnapshot_pk] PRIMARY KEY CLUSTERED  ([TagDate], [FunctionFilterRid], [AgentCodeIn]) ON [OLTP_DFG]
GO

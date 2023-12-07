CREATE TABLE [dbo].[CreditAgentGroupAgent]
(
[RowID] [bigint] NOT NULL DEFAULT ((0)),
[GroupRID] [bigint] NOT NULL DEFAULT ((0)),
[CrtTimestamp] [datetime2] NOT NULL DEFAULT ([dbo].[fnUTC8Now]()),
[AgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL DEFAULT (''),
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL DEFAULT ('A'),
[UpdBy] [bigint] NOT NULL DEFAULT ((0)),
[UpdDT] [datetime2] NOT NULL DEFAULT ([dbo].[fnUTC8Now]())
)
GO
ALTER TABLE [dbo].[CreditAgentGroupAgent] ADD CONSTRAINT [PK_CreditAgentGroupAgent] PRIMARY KEY CLUSTERED ([RowID])
GO

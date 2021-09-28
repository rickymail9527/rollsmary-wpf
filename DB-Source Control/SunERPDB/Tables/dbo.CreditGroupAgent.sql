CREATE TABLE [dbo].[CreditGroupAgent]
(
[RowID] [bigint] NOT NULL CONSTRAINT [DF_CreditGroupAgent_RowID] DEFAULT ((0)),
[GroupRID] [bigint] NOT NULL CONSTRAINT [DF_CreditGroupAgent_GroupRID] DEFAULT ((0)),
[CrtTimestamp] [datetime2] NOT NULL CONSTRAINT [DF_CreditGroupAgent_CrtTimestamp] DEFAULT ([dbo].[fnUTC8Now]()),
[AgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CreditGroupAgent_AgentCodeIn] DEFAULT (''),
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CreditGroupAgent_RecStatus] DEFAULT ('A'),
[UpdBy] [bigint] NOT NULL CONSTRAINT [DF_CreditGroupAgent_UpdBy] DEFAULT ((0)),
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF_CreditGroupAgent_UpdDT] DEFAULT ([dbo].[fnUTC8Now]())
)
GO
ALTER TABLE [dbo].[CreditGroupAgent] ADD CONSTRAINT [PK_CreditGroupAgent] PRIMARY KEY CLUSTERED  ([RowID])
GO

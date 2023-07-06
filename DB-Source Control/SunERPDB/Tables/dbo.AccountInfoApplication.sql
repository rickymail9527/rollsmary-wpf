CREATE TABLE [dbo].[AccountInfoApplication]
(
[RowID] [bigint] NOT NULL,
[CompNo] [int] NOT NULL CONSTRAINT [DF_AccountInfoApplication_CompNo] DEFAULT ((0)),
[CageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AccountInfoApplication_CageCodeIn] DEFAULT (''),
[AgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AccountInfoApplication_AgentCodeIn] DEFAULT (''),
[AgentUpdateJson] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AccountInfoApplication_AgentUpdateJson] DEFAULT (''),
[AgentExtUpdateJson] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AccountInfoApplication_AgentExtUpdateJson] DEFAULT (''),
[SensitiveAlteredStr] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AccountInfoApplication_SensitiveAlteredStr] DEFAULT (''),
[AllAlteredStr] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AccountInfoApplication_AllAlteredStr] DEFAULT (''),
[AllAlteredManageStr] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AccountInfoApplication_AllAlteredManageStr] DEFAULT (''),
[NegativeSMSJson] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AccountInfoApplication_NegativeSMSJson] DEFAULT (''),
[AgentTypeSMSStr] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AccountInfoApplication_AgentTypeSMSStr] DEFAULT (''),
[AgentAuthAccessJson] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AccountInfoApplication_AgentAuthAccessJson] DEFAULT (''),
[AgentTelUpdateJson] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS MASKED WITH (FUNCTION = 'partial(1, "X", 0)') NULL CONSTRAINT [DF_AccountInfoApplication_AgentTelUpdateJson] DEFAULT ('')
)
GO
ALTER TABLE [dbo].[AccountInfoApplication] ADD CONSTRAINT [PK_AccountInfoApplication] PRIMARY KEY CLUSTERED ([RowID])
GO

CREATE TABLE [dbo].[AgentAccTypeSynLog]
(
[AgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentAccTypeSynLog_AgentCodeIn] DEFAULT (''),
[ApiName] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF_AgentAccTypeSynLog_UpdDT] DEFAULT ([dbo].[fnUTC8Now]()),
[SyncCrtTimestamp] [datetime2] NOT NULL CONSTRAINT [DF_AgentAccTypeSynLog_SyncCrtTimestamp] DEFAULT ([dbo].[fnUTC8Now]()),
[SyncDoneDT] [datetime2] NOT NULL CONSTRAINT [DF_AgentAccTypeSynLog_SyncDoneDT] DEFAULT ([dbo].[fnUTC8Now]()),
[AccountType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentAccTypeSynLog_AccountType] DEFAULT (''),
[IsArrears100Days] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentAccTypeSynLog_IsArrears100Days] DEFAULT ('N'),
[ReferRID] [bigint] NOT NULL CONSTRAINT [DF_AgentAccTypeSynLog_ReferRID] DEFAULT ((0)),
[QueryStr] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentAccTypeSynLog_QueryStr] DEFAULT (''),
[PostData] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentAccTypeSynLog_PostData] DEFAULT (''),
[CrtTimestamp] [datetime2] NOT NULL CONSTRAINT [DF_AgentAccTypeSynLog_CrtTimestamp] DEFAULT ([dbo].[fnUTC8Now]())
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[AgentAccTypeSynLog] ADD CONSTRAINT [PK_AgentAccTypeSynLog] PRIMARY KEY CLUSTERED  ([AgentCodeIn], [ApiName]) ON [OLTP_DFG]
GO

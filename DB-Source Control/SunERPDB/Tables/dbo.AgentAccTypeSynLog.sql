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
EXEC sp_addextendedproperty N'MS_Description', N'OP#36540  ', 'SCHEMA', N'dbo', 'TABLE', N'AgentAccTypeSynLog', 'COLUMN', N'AgentCodeIn'
GO
EXEC sp_addextendedproperty N'MS_Description', N'這條Rec創建日期', 'SCHEMA', N'dbo', 'TABLE', N'AgentAccTypeSynLog', 'COLUMN', N'CrtTimestamp'
GO
EXEC sp_addextendedproperty N'MS_Description', N'欠M100天(扣除個人)/壞賬/停M戶口', 'SCHEMA', N'dbo', 'TABLE', N'AgentAccTypeSynLog', 'COLUMN', N'IsArrears100Days'
GO
EXEC sp_addextendedproperty N'MS_Description', N'eAPILogDone.wPostData', 'SCHEMA', N'dbo', 'TABLE', N'AgentAccTypeSynLog', 'COLUMN', N'PostData'
GO
EXEC sp_addextendedproperty N'MS_Description', N'eAPILogDone.wQueryStr', 'SCHEMA', N'dbo', 'TABLE', N'AgentAccTypeSynLog', 'COLUMN', N'QueryStr'
GO
EXEC sp_addextendedproperty N'MS_Description', N'eAPILogDone.RowID', 'SCHEMA', N'dbo', 'TABLE', N'AgentAccTypeSynLog', 'COLUMN', N'ReferRID'
GO

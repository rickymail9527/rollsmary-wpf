CREATE TABLE [dbo].[RollingCentreSpecialSet]
(
[RowID] [bigint] NOT NULL CONSTRAINT [DF_RollingCentreSpecialSet_RowID] DEFAULT (''),
[CrtTimestamp] [datetime2] NOT NULL CONSTRAINT [DF_RollingCentreSpecialSet_CrtTimestamp] DEFAULT ([dbo].[fnUTC8Now]()),
[AgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_RollingCentreSpecialSet_AgentCodeIn] DEFAULT (''),
[IncludeType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_RollingCentreSpecialSet_IncludeType] DEFAULT (''),
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_RollingCentreSpecialSet_RecStatus] DEFAULT ('A'),
[UpdBy] [bigint] NOT NULL CONSTRAINT [DF_RollingCentreSpecialSet_UpdBy] DEFAULT ((0)),
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF_RollingCentreSpecialSet_UpdDT] DEFAULT ([dbo].[fnUTC8Now]())
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[RollingCentreSpecialSet] ADD CONSTRAINT [PK_RollingCentreSpecialSet] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
EXEC sp_addextendedproperty N'MS_Description', N'代理', 'SCHEMA', N'dbo', 'TABLE', N'RollingCentreSpecialSet', 'COLUMN', N'AgentCodeIn'
GO
EXEC sp_addextendedproperty N'MS_Description', N'類別：EXCLUDE_AGENT 不包含戶口/INCLUDE_AGENT 包含戶口/EXCLUSE_LINE 不包含下線/INCLUDE_LINE包含下線', 'SCHEMA', N'dbo', 'TABLE', N'RollingCentreSpecialSet', 'COLUMN', N'IncludeType'
GO
EXEC sp_addextendedproperty N'MS_Description', N'一條龍特別轉碼設定RowID', 'SCHEMA', N'dbo', 'TABLE', N'RollingCentreSpecialSet', 'COLUMN', N'RowID'
GO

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

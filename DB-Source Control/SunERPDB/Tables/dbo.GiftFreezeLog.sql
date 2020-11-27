CREATE TABLE [dbo].[GiftFreezeLog]
(
[RowID] [bigint] NOT NULL,
[AgentCodeIn] [varchar] (14) NOT NULL,
[CrtTimeStamp] [datetime2] NOT NULL,
[Category] [varchar] (10) NOT NULL CONSTRAINT [DF_GiftFreezeLog_Category] DEFAULT (''),
[FreezeType] [varchar] (30) NOT NULL,
[FromFreezeType] [varchar] (30) NOT NULL CONSTRAINT [DF_GiftFreezeLog_FromFreezeType] DEFAULT (''),
[CurrentFreezeType] [varchar] (30) NOT NULL CONSTRAINT [DF_GiftFreezeLog_CurrentFreezeType] DEFAULT (''),
[UpdBy] [bigint] NOT NULL
)
GO
ALTER TABLE [dbo].[GiftFreezeLog] ADD CONSTRAINT [PK_GiftFreezeLog] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [NI_GiftFreezeLog_1] ON [dbo].[GiftFreezeLog] ([CurrentFreezeType]) ON [OLTP_IFG]
GO

CREATE TABLE [dbo].[ChatUserActivity]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[UserRID] [bigint] NOT NULL,
[ActivityStatus] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[OfflineChatUserActivityRID] [bigint] NOT NULL,
[CrtTimestamp] [datetime2] NOT NULL,
[UpdBy] [bigint] NOT NULL,
[UpdDT] [datetime2] NOT NULL,
[GroupType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL
)
GO
ALTER TABLE [dbo].[ChatUserActivity] ADD CONSTRAINT [PK_ChatUserActivity] PRIMARY KEY CLUSTERED ([RowID])
GO

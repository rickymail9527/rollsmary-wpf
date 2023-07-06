CREATE TABLE [dbo].[SupremeAgentChatRoom]
(
[RowID] [bigint] NOT NULL,
[DialCode] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[Tel] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[ChatUserId] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[UserName] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[FullName] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[RoomId] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[RoomType] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[IsAlert] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_SupremeAgentChatRoom_IsAlert] DEFAULT ('Y'),
[LastCleanHistoryTime] [datetime2] NULL,
[SelfDestructDurationInSecond] [int] NOT NULL CONSTRAINT [DF_SupremeAgentChatRoom_SelfDestructDurationInSecond] DEFAULT ((0)),
[SelfDestructTime] [datetime2] NULL,
[LastReadTime] [datetime2] NULL
)
GO
ALTER TABLE [dbo].[SupremeAgentChatRoom] ADD CONSTRAINT [PK_SupremeAgentChatRoom] PRIMARY KEY CLUSTERED ([RowID])
GO

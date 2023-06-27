CREATE TABLE [dbo].[SupremeAgentChatRoomLoginInfo]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[CrtTimestamp] [datetime2] NOT NULL CONSTRAINT [DF_SupremeAgentChatRoomLoginInfo_CrtTimestamp] DEFAULT ([dbo].[fnUTC8Now]()),
[LoginId] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_SupremeAgentChatRoomLoginInfo_LoginId] DEFAULT (''),
[DialCode] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_SupremeAgentChatRoomLoginInfo_DialCode] DEFAULT (''),
[Tel] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_SupremeAgentChatRoomLoginInfo_Tel] DEFAULT (''),
[ChatUserId] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_SupremeAgentChatRoomLoginInfo_ChatUserId] DEFAULT (''),
[UserName] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_SupremeAgentChatRoomLoginInfo_UserName] DEFAULT (''),
[FullName] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_SupremeAgentChatRoomLoginInfo_FullName] DEFAULT (''),
[ADAccount] [varchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_SupremeAgentChatRoomLoginInfo_ADAccount] DEFAULT (''),
[IsAppUse] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_SupremeAgentChatRoomLoginInfo_IsAppUse] DEFAULT ('N'),
[AuthToken] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_SupremeAgentChatRoomLoginInfo_AuthToken] DEFAULT (''),
[GlobalAuthToken] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_SupremeAgentChatRoomLoginInfo_GlobalAuthToken] DEFAULT ('')
)
GO
ALTER TABLE [dbo].[SupremeAgentChatRoomLoginInfo] ADD CONSTRAINT [PK_SupremeAgentChatRoomLoginInfo] PRIMARY KEY CLUSTERED ([RowID])
GO

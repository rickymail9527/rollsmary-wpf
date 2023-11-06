CREATE TABLE [dbo].[ChatUser]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[UserRID] [bigint] NOT NULL,
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[ChatUserID] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[AuthToken] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[ChatName] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[CrtTimestamp] [datetime2] NOT NULL,
[UpdBy] [bigint] NOT NULL,
[UpdDT] [datetime2] NOT NULL
)
GO
ALTER TABLE [dbo].[ChatUser] ADD CONSTRAINT [PK_ChatUser] PRIMARY KEY CLUSTERED ([RowID])
GO

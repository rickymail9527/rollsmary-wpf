CREATE TABLE [dbo].[SupremeAdminLoginInfo]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[CrtTimestamp] [datetime2] NOT NULL CONSTRAINT [DF_SupremeAdminLoginInfo_CrtTimestamp] DEFAULT ([dbo].[fnUTC8Now]()),
[SessionToken] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_SupremeAdminLoginInfo_SessionToken] DEFAULT (''),
[UserRid] [bigint] NOT NULL CONSTRAINT [DF_SupremeAdminLoginInfo_UserRid] DEFAULT ((0)),
[LoginTime] [datetime2] NOT NULL CONSTRAINT [DF_SupremeAdminLoginInfo_LoginTime] DEFAULT ([dbo].[fnUTC8Now]()),
[LogoutTime] [datetime2] NULL,
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_SupremeAdminLoginInfo_RecStatus] DEFAULT ('A'),
[Remark] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_SupremeAdminLoginInfo_Remark] DEFAULT (''),
[IpAddress] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_SupremeAdminLoginInfo_IpAddress] DEFAULT ('')
)
GO
ALTER TABLE [dbo].[SupremeAdminLoginInfo] ADD CONSTRAINT [PK_SupremeAdminLoginInfo] PRIMARY KEY CLUSTERED ([RowID])
GO

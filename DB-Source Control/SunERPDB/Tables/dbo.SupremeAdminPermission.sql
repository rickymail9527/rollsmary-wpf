CREATE TABLE [dbo].[SupremeAdminPermission]
(
[UserRid] [bigint] NOT NULL,
[FunctionCode] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[CrtTimestamp] [datetime2] NOT NULL CONSTRAINT [DF_SupremeAdminPermission_CrtTimestamp] DEFAULT ([dbo].[fnUTC8Now]()),
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_SupremeAdminPermission_RecStatus] DEFAULT ('A'),
[UpdBy] [bigint] NOT NULL CONSTRAINT [DF_SupremeAdminPermission_UpdBy] DEFAULT ((1000000000)),
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF_SupremeAdminPermission_UpdDT] DEFAULT ([dbo].[fnUTC8Now]())
)
GO
ALTER TABLE [dbo].[SupremeAdminPermission] ADD CONSTRAINT [PK_SupremeAdminPermission] PRIMARY KEY CLUSTERED ([UserRid], [FunctionCode])
GO

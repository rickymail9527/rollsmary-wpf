CREATE TABLE [dbo].[SupremeAgentPrivatePermission]
(
[DialCode] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_SupremeAgentPrivatePermission_DialCode] DEFAULT (''),
[Tel] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_SupremeAgentPrivatePermission_Tel] DEFAULT (''),
[FunctionCode] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_SupremeAgentPrivatePermission_FunctionCode] DEFAULT (''),
[CrtTimestamp] [datetime2] NOT NULL CONSTRAINT [DF_SupremeAgentPrivatePermission_CrtTimestamp] DEFAULT ([dbo].[fnUTC8Now]()),
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_SupremeAgentPrivatePermission_RecStatus] DEFAULT ('A'),
[UpdBy] [bigint] NOT NULL CONSTRAINT [DF_SupremeAgentPrivatePermission_UpdBy] DEFAULT ((1000000000)),
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF_SupremeAgentPrivatePermission_UpdDT] DEFAULT ([dbo].[fnUTC8Now]())
)
GO
ALTER TABLE [dbo].[SupremeAgentPrivatePermission] ADD CONSTRAINT [PK_SupremeAgentPrivatePermission] PRIMARY KEY CLUSTERED ([DialCode], [Tel], [FunctionCode])
GO

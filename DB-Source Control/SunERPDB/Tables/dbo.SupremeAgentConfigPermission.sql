CREATE TABLE [dbo].[SupremeAgentConfigPermission]
(
[DialCode] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_SupremeAgentConfigPermission_DialCode] DEFAULT (''),
[Tel] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_SupremeAgentConfigPermission_Tel] DEFAULT (''),
[FunctionCode] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_SupremeAgentConfigPermission_FunctionCode] DEFAULT (''),
[SeqNo] [int] NOT NULL CONSTRAINT [DF_SupremeAgentConfigPermission_SeqNo] DEFAULT ((0)),
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_SupremeAgentConfigPermission_RecStatus] DEFAULT ('A'),
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF_SupremeAgentConfigPermission_UpdDT] DEFAULT ([dbo].[fnUTC8Now]())
)
GO
ALTER TABLE [dbo].[SupremeAgentConfigPermission] ADD CONSTRAINT [PK_SupremeAgentConfigPermission] PRIMARY KEY CLUSTERED ([DialCode], [Tel], [FunctionCode])
GO

CREATE TABLE [dbo].[SupremeAgentPermissionDtl]
(
[AgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[DialCode] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[Tel] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[RecType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_SupremeAgentPermissionDtl_RecType] DEFAULT ('AGENT'),
[RelateAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[CrtTimestamp] [datetime2] NOT NULL CONSTRAINT [DF_SupremeAgentPermissionDtl_CrtTimestamp] DEFAULT ([dbo].[fnUTC8Now]()),
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_SupremeAgentPermissionDtl_RecStatus] DEFAULT ('A'),
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF_SupremeAgentPermissionDtl_UpdDT] DEFAULT ([dbo].[fnUTC8Now]())
)
GO
ALTER TABLE [dbo].[SupremeAgentPermissionDtl] ADD CONSTRAINT [PK_SupremeAgentPermissionDtl] PRIMARY KEY CLUSTERED ([AgentCodeIn], [DialCode], [Tel], [RecType])
GO

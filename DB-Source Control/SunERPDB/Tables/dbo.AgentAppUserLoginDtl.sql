CREATE TABLE [dbo].[AgentAppUserLoginDtl]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[CrtTimestamp] [datetime2] NOT NULL,
[AppId] [varchar] (80) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[DialCode] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[Tel] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[LoginStatus] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[ApiName] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[ApiRequestStr] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[SysStatus] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[ErrCode] [int] NOT NULL,
[ErrMsg] [nvarchar] (2000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
)
GO
ALTER TABLE [dbo].[AgentAppUserLoginDtl] ADD CONSTRAINT [PK_AgentAppUserLoginDtl] PRIMARY KEY CLUSTERED ([RowID])
GO

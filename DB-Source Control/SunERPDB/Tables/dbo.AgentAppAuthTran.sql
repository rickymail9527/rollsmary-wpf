CREATE TABLE [dbo].[AgentAppAuthTran]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[DialCode] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[Tel] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[ProcessType] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[OneTimePassword] [varchar] (8) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[JsonStr] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentAppAuthTran_JsonStr] DEFAULT (''),
[Status] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[FailCnt] [int] NOT NULL CONSTRAINT [DF_AgentAppAuthTran_FailCnt] DEFAULT ((0)),
[DayRestCnt] [int] NOT NULL CONSTRAINT [DF_AgentAppAuthTran_DayRestCnt] DEFAULT ((0)),
[CrtdDT] [datetime2] NOT NULL CONSTRAINT [DF_AgentAppAuthTran_CrtdDT] DEFAULT (getutcdate()),
[UpdDT] [datetime2] NULL
)
GO
ALTER TABLE [dbo].[AgentAppAuthTran] ADD CONSTRAINT [PK_AgentAppAuthTran] PRIMARY KEY CLUSTERED ([RowID])
GO

CREATE TABLE [dbo].[ProgramCentreExchangeLog]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[ProgramCentreRID] [bigint] NOT NULL,
[CrtTimestamp] [datetime2] NOT NULL,
[SeqNo] [int] NOT NULL,
[TranType] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[AgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[CurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[Amount] [numeric] (18, 4) NOT NULL,
[Remark] [nvarchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[AgentCode] [nvarchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[Cname] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[GuidGen] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[GuidVoid] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_ProgramCentreExchangeLog_RecStatus] DEFAULT ('A'),
[UpdBy] [bigint] NOT NULL,
[UpdDT] [datetime2] NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[ProgramCentreExchangeLog] ADD CONSTRAINT [PK_ProgramCentreExchangeLog] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
EXEC sp_addextendedproperty N'MS_Description', N'A/T - 取消', 'SCHEMA', N'dbo', 'TABLE', N'ProgramCentreExchangeLog', 'COLUMN', N'RecStatus'
GO

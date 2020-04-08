CREATE TABLE [dbo].[Program]
(
[RowID] [bigint] NOT NULL,
[CrtTimestamp] [datetime2] NOT NULL CONSTRAINT [DF_Program_CrtTimestamp] DEFAULT ([dbo].[fnUTC8Now]()),
[ProgramGroupRID] [bigint] NOT NULL CONSTRAINT [DF_Program_ProgramGroupRID] DEFAULT ((0)),
[RefNo] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_Program_RefNo] DEFAULT (''),
[ProgramName] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_Program_ProgramName] DEFAULT (''),
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_Program_RecStatus] DEFAULT ('A'),
[CurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_Program_CurrCode] DEFAULT (''),
[ShowType] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_Program_ShowType] DEFAULT ('A'),
[RollingMultipleSet] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_Program_RollingMultipleSet] DEFAULT (''),
[CapitalType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_Program_CapitalType] DEFAULT (''),
[CapitalAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_Program_CapitalAmt] DEFAULT ((0)),
[UpdBy] [bigint] NOT NULL CONSTRAINT [DF_Program_UpdBy] DEFAULT ((0)),
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF_Program_UpdDT] DEFAULT ([dbo].[fnUTC8Now]())
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[Program] ADD CONSTRAINT [PK_Program] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [Program_idx01] ON [dbo].[Program] ([ProgramGroupRID]) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [Program_idx02] ON [dbo].[Program] ([RefNo]) ON [OLTP_IFG]
GO
EXEC sp_addextendedproperty N'MS_Description', N'P - 待處理
R - 準備完成
A - 進行中
S - 已結算
T - 取消', 'SCHEMA', N'dbo', 'TABLE', N'Program', 'COLUMN', N'RecStatus'
GO
EXEC sp_addextendedproperty N'MS_Description', N'轉碼倍數', 'SCHEMA', N'dbo', 'TABLE', N'Program', 'COLUMN', N'RollingMultipleSet'
GO
EXEC sp_addextendedproperty N'MS_Description', N'數類', 'SCHEMA', N'dbo', 'TABLE', N'Program', 'COLUMN', N'ShowType'
GO

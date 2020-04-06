CREATE TABLE [dbo].[ProgramGroup]
(
[RowID] [bigint] NOT NULL,
[CompNo] [int] NOT NULL CONSTRAINT [DF_ProgramGroup_CompNo] DEFAULT ((0)),
[CageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_ProgramGroup_CageCodeIn] DEFAULT (''),
[CrtTimestamp] [datetime2] NOT NULL CONSTRAINT [DF_ProgramGroup_CrtTimestamp] DEFAULT ([dbo].[fnUTC8Now]()),
[GroupName] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_ProgramGroup_GroupName] DEFAULT (''),
[StartDate] [date] NOT NULL CONSTRAINT [DF_ProgramGroup_StartDate] DEFAULT ([dbo].[fnUTC8Now]()),
[EndDate] [date] NOT NULL CONSTRAINT [DF_ProgramGroup_EndDate] DEFAULT ([dbo].[fnUTC8Now]()),
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_ProgramGroup_RecStatus] DEFAULT ('A'),
[UpdBy] [bigint] NOT NULL CONSTRAINT [DF_ProgramGroup_UpdBy] DEFAULT ((0)),
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF_ProgramGroup_UpdDT] DEFAULT ([dbo].[fnUTC8Now]())
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[ProgramGroup] ADD CONSTRAINT [PK_ProgramGroup] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [ProgramGroup_idx01] ON [dbo].[ProgramGroup] ([StartDate], [EndDate], [RecStatus]) INCLUDE ([RowID]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
EXEC sp_addextendedproperty N'MS_Description', N'CompNo 公司編號', 'SCHEMA', N'dbo', 'TABLE', N'ProgramGroup', 'COLUMN', N'CompNo'
GO
EXEC sp_addextendedproperty N'MS_Description', N'結束日期', 'SCHEMA', N'dbo', 'TABLE', N'ProgramGroup', 'COLUMN', N'EndDate'
GO
EXEC sp_addextendedproperty N'MS_Description', N'P - 待處理
R - 準備完成
A - 進行中
S - 已結算
T - 取消', 'SCHEMA', N'dbo', 'TABLE', N'ProgramGroup', 'COLUMN', N'RecStatus'
GO
EXEC sp_addextendedproperty N'MS_Description', N'開始日期', 'SCHEMA', N'dbo', 'TABLE', N'ProgramGroup', 'COLUMN', N'StartDate'
GO

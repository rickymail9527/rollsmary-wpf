CREATE TABLE [dbo].[ProgramDtl]
(
[RowID] [bigint] NOT NULL,
[CrtTimestamp] [datetime2] NOT NULL CONSTRAINT [DF_ProgramDtl_CrtTimestamp] DEFAULT ([dbo].[fnUTC8Now]()),
[ProgramRID] [bigint] NOT NULL CONSTRAINT [DF_ProgramDtl_ProgramRID] DEFAULT ((0)),
[ProgramDtlName] [nvarchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_ProgramDtl_ProgramDtlName] DEFAULT (''),
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_ProgramDtl_RecStatus] DEFAULT ('A'),
[UpdBy] [bigint] NOT NULL CONSTRAINT [DF_ProgramDtl_UpdBy] DEFAULT ((0)),
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF_ProgramDtl_UpdDT] DEFAULT ([dbo].[fnUTC8Now]())
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[ProgramDtl] ADD CONSTRAINT [PK_ProgramDtl] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [ProgramDtl_idx02] ON [dbo].[ProgramDtl] ([ProgramDtlName]) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [ProgramDtl_idx01] ON [dbo].[ProgramDtl] ([ProgramRID]) ON [OLTP_IFG]
GO
EXEC sp_addextendedproperty N'MS_Description', N'A - 進行中
T - 取消', 'SCHEMA', N'dbo', 'TABLE', N'ProgramDtl', 'COLUMN', N'RecStatus'
GO

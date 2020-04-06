CREATE TABLE [dbo].[ProgramCompSet]
(
[RowID] [bigint] NOT NULL,
[CompNo] [int] NOT NULL CONSTRAINT [DF_ProgramCompSet_CompNo] DEFAULT ((0)),
[CageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_ProgramCompSet_CageCodeIn] DEFAULT (''),
[CrtTimestamp] [datetime2] NOT NULL CONSTRAINT [DF_ProgramCompSet_CrtTimestamp] DEFAULT ([dbo].[fnUTC8Now]()),
[ProgramDtlRID] [bigint] NOT NULL CONSTRAINT [DF_ProgramCompSet_ProgrmDtlRID] DEFAULT ((0)),
[UpdBy] [bigint] NOT NULL CONSTRAINT [DF_ProgramCompSet_UpdBy] DEFAULT ((0)),
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF_ProgramCompSet_UpdDT] DEFAULT ([dbo].[fnUTC8Now]())
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[ProgramCompSet] ADD CONSTRAINT [PK_ProgramCompSet] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [ProgramCompSet_idx02] ON [dbo].[ProgramCompSet] ([CompNo], [CageCodeIn]) INCLUDE ([RowID]) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [ProgramCompSet_idx01] ON [dbo].[ProgramCompSet] ([ProgramDtlRID]) ON [OLTP_IFG]
GO
EXEC sp_addextendedproperty N'MS_Description', N'CompNo 公司編號', 'SCHEMA', N'dbo', 'TABLE', N'ProgramCompSet', 'COLUMN', N'CompNo'
GO

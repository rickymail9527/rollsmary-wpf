CREATE TABLE [dbo].[ProgramCommSet]
(
[RowID] [bigint] NOT NULL,
[CrtTimestamp] [datetime2] NOT NULL CONSTRAINT [DF_ProgramCommSet_CrtTimestamp] DEFAULT ([dbo].[fnUTC8Now]()),
[CommRate] [numeric] (12, 6) NOT NULL CONSTRAINT [DF_ProgramCommSet_CommRate] DEFAULT ((0)),
[RewardsRate] [numeric] (12, 6) NOT NULL CONSTRAINT [DF_ProgramCommSet_RewardsRate] DEFAULT ((0)),
[ProgramDtlRID] [bigint] NOT NULL CONSTRAINT [DF_ProgramCommSet_ProgrmDtlRID] DEFAULT ((0)),
[RangeStart] [int] NOT NULL CONSTRAINT [DF_ProgramCommSet_RangeStart] DEFAULT ((0)),
[RangeEnd] [int] NOT NULL CONSTRAINT [DF_ProgramCommSet_RangeEnd] DEFAULT ((0)),
[UpdBy] [bigint] NOT NULL CONSTRAINT [DF_ProgramCommSet_UpdBy] DEFAULT ((0)),
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF_ProgramCommSet_UpdDT] DEFAULT ([dbo].[fnUTC8Now]())
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[ProgramCommSet] ADD CONSTRAINT [PK_ProgramCommSet] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [ProgramCommSet_idx01] ON [dbo].[ProgramCommSet] ([ProgramDtlRID]) ON [OLTP_IFG]
GO
EXEC sp_addextendedproperty N'MS_Description', N'佣金率', 'SCHEMA', N'dbo', 'TABLE', N'ProgramCommSet', 'COLUMN', N'CommRate'
GO
EXEC sp_addextendedproperty N'MS_Description', N'可禮還金率', 'SCHEMA', N'dbo', 'TABLE', N'ProgramCommSet', 'COLUMN', N'RewardsRate'
GO

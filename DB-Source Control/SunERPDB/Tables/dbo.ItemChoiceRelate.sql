CREATE TABLE [dbo].[ItemChoiceRelate]
(
[RowID] [bigint] NOT NULL,
[ItemChoiceRID] [bigint] NOT NULL,
[ItemChoiceDtlRID] [bigint] NOT NULL,
[UpdBy] [bigint] NOT NULL,
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF_ItemChoiceRelate_UpdDT] DEFAULT ([dbo].[fnUTC8Now]())
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[ItemChoiceRelate] ADD CONSTRAINT [PK_ItemChoiceRelate] PRIMARY KEY CLUSTERED  ([RowID], [ItemChoiceRID], [ItemChoiceDtlRID]) ON [OLTP_DFG]
GO

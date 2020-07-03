CREATE TABLE [dbo].[eForeignTranDtlRoll]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wForeignTranDtlRID] [bigint] NOT NULL,
[wCapitalType] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCapital] [numeric] (18, 4) NOT NULL,
[wRolling] [numeric] (18, 4) NOT NULL,
[wCommRate] [numeric] (18, 4) NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eForeignTranDtlRoll] ADD CONSTRAINT [PK_eForeignTranDtlRoll] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

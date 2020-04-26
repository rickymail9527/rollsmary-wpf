CREATE TABLE [dbo].[eCustWinLossDtl]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wCustWinLossTranRID] [bigint] NOT NULL,
[wTableCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wSeatID] [int] NOT NULL,
[wCapital] [numeric] (18, 4) NULL,
[wWinLoss] [numeric] (18, 4) NULL,
[wRolling] [numeric] (18, 4) NULL,
[wUpdBy] [bigint] NULL,
[wUpdDt] [datetime2] NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eCustWinLossDtl] ADD CONSTRAINT [PK_eCustWinLossDtl] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [PI_eCustWinLossDtl_01] ON [dbo].[eCustWinLossDtl] ([wCustWinLossTranRID]) INCLUDE ([wCapital], [wRolling], [wSeatID], [wTableCodeIn], [wWinLoss]) ON [OLTP_DFG]
GO

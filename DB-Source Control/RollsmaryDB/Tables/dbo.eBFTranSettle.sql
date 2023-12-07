CREATE TABLE [dbo].[eBFTranSettle]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL,
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wBFRID] [bigint] NULL,
[wSettleRID] [bigint] NULL,
[wAmount] [numeric] (18, 4) NULL,
[wUpdBy] [bigint] NULL,
[wUpdDt] [datetime2] NULL CONSTRAINT [DF__eBFTranSe__wUpdD__23AAD175] DEFAULT ([dbo].[fnUTC8Now]()),
[wSettleInstantTranNo] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wFxRate] [numeric] (12, 6) NULL,
[wAmountHKD] [numeric] (18, 4) NULL,
[wGuid] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [OLTP_DFG]
WITH
(
DATA_COMPRESSION = PAGE
)
GO
ALTER TABLE [dbo].[eBFTranSettle] ADD CONSTRAINT [PK_eBFTranSettle] PRIMARY KEY NONCLUSTERED  ([RowID]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE CLUSTERED INDEX [IdxC_eBFTranSettle_01_wBFRID] ON [dbo].[eBFTranSettle] ([wBFRID]) WITH (DATA_COMPRESSION = PAGE) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [IdxNC_eBFTranSettle_02_wBFRID] ON [dbo].[eBFTranSettle] ([wSettleRID]) INCLUDE ([wAmount], [wBFRID]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO

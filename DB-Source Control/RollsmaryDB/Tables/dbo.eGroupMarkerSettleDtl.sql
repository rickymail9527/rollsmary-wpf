CREATE TABLE [dbo].[eGroupMarkerSettleDtl]
(
[RowID] [bigint] NOT NULL,
[wRefRID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL,
[wCageCodeIn] [bigint] NOT NULL,
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRolling] [numeric] (18, 4) NOT NULL,
[wWinLoss] [numeric] (18, 4) NOT NULL,
[wTips] [numeric] (18, 4) NOT NULL,
[wSettleAmount] [numeric] (18, 4) NOT NULL,
[wCompSettleAmt] [numeric] (18, 4) NOT NULL,
[wGrpSettleAmt] [numeric] (18, 4) NOT NULL,
[wExtGrpProfitRate] [numeric] (12, 6) NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eGroupMarkerSettleDtl] ADD CONSTRAINT [PK_eGroupMarkerSettleDtl] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [PI_eGroupMarkerSettleDtl01] ON [dbo].[eGroupMarkerSettleDtl] ([wRefRID]) INCLUDE ([wCompNo], [wCompSettleAmt], [wCurrCode], [wGrpSettleAmt], [wSettleAmount]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO

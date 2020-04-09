CREATE TABLE [dbo].[eBonusPointsSettle]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL,
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wBonusRID] [bigint] NULL,
[wAmount] [numeric] (18, 4) NULL,
[wSettleTranNo] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wSettleInstantTranNo] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wUpdBy] [bigint] NULL,
[wUpdDt] [datetime2] NULL CONSTRAINT [DF__eBonusPoi__wUpdD__2FA69406] DEFAULT ([dbo].[fnUTC8Now]())
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eBonusPointsSettle] ADD CONSTRAINT [PK_eBonusPointsSettle] PRIMARY KEY NONCLUSTERED  ([RowID]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE CLUSTERED INDEX [CI_BonusRID] ON [dbo].[eBonusPointsSettle] ([wBonusRID]) ON [OLTP_DFG]
GO

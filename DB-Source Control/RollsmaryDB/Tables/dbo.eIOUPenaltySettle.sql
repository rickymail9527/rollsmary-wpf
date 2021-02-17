CREATE TABLE [dbo].[eIOUPenaltySettle]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL,
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wPenaltyRID] [bigint] NULL,
[wSettleRID] [bigint] NULL,
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wFxRate] [numeric] (12, 6) NULL,
[wAmount] [numeric] (18, 4) NULL,
[wAmountHKD] [numeric] (18, 4) NULL,
[wType] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wUpdBy] [bigint] NULL,
[wUpdDt] [datetime2] NULL,
[wSettleInstantTranNo] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wMType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wAmountOrg] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eIOUPenal__wAmou__1CF548F3] DEFAULT ((0))
) ON [OLTP_DFG]
WITH
(
DATA_COMPRESSION = PAGE
)
GO
ALTER TABLE [dbo].[eIOUPenaltySettle] ADD CONSTRAINT [PK_eIOUPenaltySettle] PRIMARY KEY CLUSTERED  ([RowID]) WITH (DATA_COMPRESSION = PAGE) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [PI_eIOUPenaltySettle01] ON [dbo].[eIOUPenaltySettle] ([wPenaltyRID]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO

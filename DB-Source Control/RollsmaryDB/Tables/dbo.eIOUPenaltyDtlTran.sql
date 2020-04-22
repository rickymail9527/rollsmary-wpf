CREATE TABLE [dbo].[eIOUPenaltyDtlTran]
(
[RowID] [bigint] NOT NULL,
[wPenaltyDtlRID] [bigint] NULL,
[wPenaltySettleRID] [bigint] NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCurDateTime] [datetime2] NULL,
[wFreezeRate] [numeric] (12, 6) NULL,
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wFxRate] [numeric] (12, 6) NULL,
[wAmount] [numeric] (18, 4) NULL,
[wAmountHKD] [numeric] (18, 4) NULL,
[wType] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wUpdBy] [bigint] NULL,
[wUpdDt] [datetime2] NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eIOUPenaltyDtlTran] ADD CONSTRAINT [PK_eIOUPenaltyDtlTran] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

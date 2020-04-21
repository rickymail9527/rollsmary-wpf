CREATE TABLE [dbo].[eIOUPenaltyAgentDtlTran]
(
[RowID] [bigint] NOT NULL,
[wPenaltyRID] [bigint] NOT NULL,
[wPenaltyDtlRID] [bigint] NOT NULL,
[wPenaltySettleRID] [bigint] NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCurDateTime] [datetime2] NOT NULL,
[wFreezeRate] [numeric] (12, 6) NOT NULL CONSTRAINT [DF__eIOUPenal__wFree__3674587D] DEFAULT ((1)),
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wFxRate] [numeric] (12, 6) NOT NULL CONSTRAINT [DF__eIOUPenal__wFxRa__37687CB6] DEFAULT ((1)),
[wAmount] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eIOUPenal__wAmou__385CA0EF] DEFAULT ((0)),
[wAmountHKD] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eIOUPenal__wAmou__3950C528] DEFAULT ((0)),
[wType] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eIOUPenal__wType__3A44E961] DEFAULT (''),
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wTotSettleAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eIOUPenal__wTotS__3B390D9A] DEFAULT ((0)),
[wTotSettleAmtHKD] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eIOUPenal__wTotS__3C2D31D3] DEFAULT ((0)),
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wFreezeDtlRID] [bigint] NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eIOUPenaltyAgentDtlTran] ADD CONSTRAINT [PK_eIOUPenaltyAgentDtlTran] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [PI_eIOUPenaltyAgentDtlTran01] ON [dbo].[eIOUPenaltyAgentDtlTran] ([wPenaltyRID], [wPenaltyDtlRID], [wAgentCodeIn]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO

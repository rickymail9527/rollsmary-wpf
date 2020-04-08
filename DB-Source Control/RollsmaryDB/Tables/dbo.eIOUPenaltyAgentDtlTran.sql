CREATE TABLE [dbo].[eIOUPenaltyAgentDtlTran]
(
[RowID] [bigint] NOT NULL,
[wPenaltyRID] [bigint] NOT NULL,
[wPenaltyDtlRID] [bigint] NOT NULL,
[wPenaltySettleRID] [bigint] NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCurDateTime] [datetime2] NOT NULL,
[wFreezeRate] [numeric] (12, 6) NOT NULL CONSTRAINT [DF__eIOUPenal__wFree__1CBF7372] DEFAULT ((1)),
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wFxRate] [numeric] (12, 6) NOT NULL CONSTRAINT [DF__eIOUPenal__wFxRa__1DB397AB] DEFAULT ((1)),
[wAmount] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eIOUPenal__wAmou__1EA7BBE4] DEFAULT ((0)),
[wAmountHKD] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eIOUPenal__wAmou__1F9BE01D] DEFAULT ((0)),
[wType] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eIOUPenal__wType__20900456] DEFAULT (''),
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wTotSettleAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eIOUPenal__wTotS__2184288F] DEFAULT ((0)),
[wTotSettleAmtHKD] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eIOUPenal__wTotS__22784CC8] DEFAULT ((0)),
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wFreezeDtlRID] [bigint] NULL
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[eIOUPenaltyAgentDtlTran] ADD CONSTRAINT [PK_eIOUPenaltyAgentDtlTran] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [PI_eIOUPenaltyAgentDtlTran01] ON [dbo].[eIOUPenaltyAgentDtlTran] ([wPenaltyRID], [wPenaltyDtlRID], [wAgentCodeIn]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO

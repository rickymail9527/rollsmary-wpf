CREATE TABLE [dbo].[eCustWinLossReading]
(
[RowID] [bigint] NOT NULL,
[wCustWinLossTranRID] [bigint] NOT NULL,
[wSeqNo] [int] NOT NULL CONSTRAINT [DF_eCustWinLossDtlReading_wSeqNo] DEFAULT ((0)),
[wCurDateTime] [datetime2] NOT NULL,
[wTableCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wBanker_NN] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eCustWinLossDtlReading_wBanker_NN] DEFAULT ((0)),
[wBanker_Cash] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eCustWinLossDtlReading_wBanker_Cash] DEFAULT ((0)),
[wPlayer_NN] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eCustWinLossDtlReading_wPlayer_NN] DEFAULT ((0)),
[wPlayer_Cash] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eCustWinLossDtlReading_wPlayer_Cash] DEFAULT ((0)),
[wBankerPair_NN] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eCustWinLossDtlReading_wBankerPair_NN] DEFAULT ((0)),
[wBankerPair_Cash] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eCustWinLossDtlReading_wBankerPair_Cash] DEFAULT ((0)),
[wPlayerPair_NN] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eCustWinLossDtlReading_wPlayerPair_NN] DEFAULT ((0)),
[wPlayerPair_Cash] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eCustWinLossDtlReading_wPlayerPair_Cash] DEFAULT ((0)),
[wTie_NN] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eCustWinLossDtlReading_wTie_NN] DEFAULT ((0)),
[wTie_Cash] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eCustWinLossDtlReading_wTie_Cash] DEFAULT ((0)),
[wIn_NN] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eCustWinLossDtlReading_wIn_NN] DEFAULT ((0)),
[wIn_Cash] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eCustWinLossDtlReading_wIn_Cash] DEFAULT ((0)),
[wOut_NN] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eCustWinLossDtlReading_wOut_NN] DEFAULT ((0)),
[wOut_Cash] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eCustWinLossDtlReading_wOut_Cash] DEFAULT ((0)),
[wTableAmt_NN] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eCustWinLossDtlReading_wTableAmt_NN] DEFAULT ((0)),
[wTableAmt_Cash] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eCustWinLossDtlReading_wTableAmt_Cash] DEFAULT ((0)),
[wWinLoss_NN] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eCustWinLossDtlReading_wWinLoss_NN] DEFAULT ((0)),
[wWinLoss_Cash] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eCustWinLossDtlReading_wWinLoss_Cash] DEFAULT ((0)),
[wRolling_NN] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eCustWinLossDtlReading_wRolling] DEFAULT ((0)),
[wRolling_Cash] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eCustWinLossReading_wRolling_Cash] DEFAULT ((0)),
[wIsCapital] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eCustWinLossReading_wIsCapital] DEFAULT ('N'),
[wCustWinLossRemarkRID] [bigint] NULL,
[wCustWinLossRemarkVoidRID] [bigint] NULL,
[wFortuneNum] [int] NOT NULL CONSTRAINT [DF_eCustWinLossReading_wFortuneNum] DEFAULT ((0)),
[wUpdBy] [bigint] NOT NULL CONSTRAINT [DF_eCustWinLossDtlReading_wUpdBy] DEFAULT ((0)),
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF_eCustWinLossDtlReading_wUpdDt] DEFAULT ([dbo].[fnUTC8Now]()),
[wAmtType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eCustWinLossReading_wAmtType] DEFAULT (''),
[wStatus] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eCustWinLossReading_wStatus] DEFAULT ('')
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eCustWinLossReading] ADD CONSTRAINT [PK_eCustWinLossReading] PRIMARY KEY NONCLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
CREATE UNIQUE CLUSTERED INDEX [PK__eCustWinLossDtlReading__20160919-102010] ON [dbo].[eCustWinLossReading] ([wCustWinLossTranRID], [wSeqNo]) ON [OLTP_DFG]
GO

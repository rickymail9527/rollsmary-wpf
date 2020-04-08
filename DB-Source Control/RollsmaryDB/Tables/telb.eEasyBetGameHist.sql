CREATE TABLE [telb].[eEasyBetGameHist]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wCompNo] [int] NOT NULL CONSTRAINT [DF_eEasyBetGameHist_wCompNo] DEFAULT ((0)),
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eEasyBetGameHist_wCageCodeIn] DEFAULT (''),
[wSessionID] [bigint] NOT NULL CONSTRAINT [DF_eEasyBetGameHist_wSessionID] DEFAULT ((0)),
[wTranType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eEasyBetGameHist_wTranType] DEFAULT (''),
[wTranDateTime] [datetime2] NOT NULL,
[wBetAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eEasyBetGameHist_wBetAmount] DEFAULT ((0)),
[wBetResult] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eEasyBetGameHist_wBetResult] DEFAULT (''),
[wWinlossAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eEasyBetGameHist_wWinlossAmt] DEFAULT ((0)),
[wTranAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eEasyBetGameHist_wTranAmt] DEFAULT ((0)),
[wBalBfAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eEasyBetGameHist_wBalBfAmt] DEFAULT ((0)),
[wBalAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eEasyBetGameHist_wBalAmt] DEFAULT ((0)),
[wNRefTranAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eEasyBetGameHist_wNRefTranAmt] DEFAULT ((0)),
[wNRefBalBfAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eEasyBetGameHist_wNRefBalBfAmt] DEFAULT ((0)),
[wNRefBalAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eEasyBetGameHist_wNRefBalAmt] DEFAULT ((0)),
[wStatus] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eEasyBetGameHist_wStatus] DEFAULT (''),
[wUpdBy] [bigint] NOT NULL CONSTRAINT [DF_eEasyBetGameHist_wUpdBy] DEFAULT ((0)),
[wUpdDt] [datetime2] NOT NULL,
[wImportRid] [bigint] NOT NULL CONSTRAINT [DF_eEasyBetGameHist_wImportRid] DEFAULT ((0)),
[wSeqNo] [bigint] NOT NULL CONSTRAINT [DF_eEasyBetGameHist_wSeqNo] DEFAULT ((0)),
[wFundInRid] [bigint] NOT NULL CONSTRAINT [DF_eEasyBetGameHist_wFundInRid] DEFAULT ((0)),
[wFundOutRid] [bigint] NOT NULL CONSTRAINT [DF_eEasyBetGameHist_wFundOutRid] DEFAULT ((0)),
[wPropsChipRollTranRid] [bigint] NOT NULL CONSTRAINT [DF_eEasyBetGameHist_wPropsChipRollTranRid] DEFAULT ((0)),
[wHasSeat] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eEasyBetG__wHasS__26595A05] DEFAULT ('Y'),
[wSeatNo] [int] NOT NULL CONSTRAINT [DF__eEasyBetG__wSeat__274D7E3E] DEFAULT ((0))
) ON [OLTP_DFG]
GO
ALTER TABLE [telb].[eEasyBetGameHist] ADD CONSTRAINT [PK_eEasyBetGameHist] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [PI_eEasyBetGameHist_02] ON [telb].[eEasyBetGameHist] ([wImportRid]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_eEasyBetGameHist_01] ON [telb].[eEasyBetGameHist] ([wSessionID], [wTranDateTime], [wSeqNo]) INCLUDE ([wBalAmt], [wNRefBalAmt]) ON [OLTP_IFG]
GO

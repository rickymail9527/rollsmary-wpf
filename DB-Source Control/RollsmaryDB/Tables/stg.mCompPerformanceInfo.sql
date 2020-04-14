CREATE TABLE [stg].[mCompPerformanceInfo]
(
[RowID] [bigint] NOT NULL IDENTITY(10000001, 1),
[wDate] [date] NOT NULL CONSTRAINT [DF__mCompPerf__wDate__7C9693B5] DEFAULT (getdate()),
[wCompNo] [int] NOT NULL,
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wTableCnt] [int] NOT NULL CONSTRAINT [DF__mCompPerf__wTabl__7D8AB7EE] DEFAULT ((0)),
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mCompPerf__wCurr__7E7EDC27] DEFAULT ('HKD'),
[wRoll_C] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__mCompPerf__wRoll__7F730060] DEFAULT ((0)),
[wRoll_S] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__mCompPerf__wRoll__00672499] DEFAULT ((0)),
[wRoll_I] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__mCompPerf__wRoll__015B48D2] DEFAULT ((0)),
[wRoll_CI] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__mCompPerf__wRoll__024F6D0B] DEFAULT ((0)),
[wRoll_MI] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__mCompPerf__wRoll__03439144] DEFAULT ((0)),
[wRoll_C_HKD] [numeric] (18, 4) NOT NULL,
[wRoll_S_HKD] [numeric] (18, 4) NOT NULL,
[wRoll_I_HKD] [numeric] (18, 4) NOT NULL,
[wRoll_CI_HKD] [numeric] (18, 4) NOT NULL,
[wRoll_MI_HKD] [numeric] (18, 4) NOT NULL,
[wWinLoss] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__mCompPerf__wWinL__0437B57D] DEFAULT ((0)),
[wInPlaceTime] [numeric] (6, 2) NOT NULL CONSTRAINT [DF__mCompPerf__wInPl__052BD9B6] DEFAULT ((0)),
[wCustWinLossTranCnt] [int] NOT NULL CONSTRAINT [DF__mCompPerf__wCust__061FFDEF] DEFAULT ((0)),
[wAgentCnt] [int] NOT NULL CONSTRAINT [DF__mCompPerf__wAgen__07142228] DEFAULT ((0)),
[wRollTranCnt] [int] NOT NULL CONSTRAINT [DF__mCompPerf__wRoll__08084661] DEFAULT ((0)),
[wTips] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__mCompPerf__wTips__08FC6A9A] DEFAULT ((0)),
[wBookingCnt] [int] NOT NULL CONSTRAINT [DF__mCompPerf__wBook__09F08ED3] DEFAULT ((0)),
[wShowType] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mCompPerf__wShow__0AE4B30C] DEFAULT (''),
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF_mCompPerformanceInfo_wUpdDt] DEFAULT ([dbo].[fnUTC8Now]())
) ON [OLTP_DFG]
GO
ALTER TABLE [stg].[mCompPerformanceInfo] ADD CONSTRAINT [PK_mCompPerformanceInfo] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

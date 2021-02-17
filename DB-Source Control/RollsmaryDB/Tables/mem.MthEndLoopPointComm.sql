CREATE TABLE [mem].[MthEndLoopPointComm]
(
[SPID] [bigint] NOT NULL CONSTRAINT [DF__MthEndLoop__SPID__468F88BF] DEFAULT (@@spid),
[wRowID] [bigint] NOT NULL,
[wRID] [bigint] NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wLocationGrp] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wFxRate] [numeric] (12, 6) NULL,
[wDrinkGrp] [int] NULL,
[wPointShare] [numeric] (18, 4) NULL,
[wPointNonShare] [numeric] (18, 4) NULL,
[wPointMix] [numeric] (18, 4) NULL,
[wPointDeduct] [numeric] (18, 4) NULL,
[wCardExpDeduct] [numeric] (18, 4) NULL,
[wComm] [numeric] (18, 4) NULL,
[wPenaltyDeductLimitOn] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wDeductPointRatio] [numeric] (18, 4) NULL,
[wDeductCardExpRatio] [numeric] (18, 4) NULL,
[wType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wIsMacauMthRate] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wFxRateType] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCommSettleCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
CONSTRAINT [PK_MthEndLoopPointComm] PRIMARY KEY NONCLUSTERED  ([SPID], [wRowID])
)
WITH
(
MEMORY_OPTIMIZED = ON,
DURABILITY = SCHEMA_ONLY
)
GO

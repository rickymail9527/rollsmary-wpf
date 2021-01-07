CREATE TABLE [mem].[MthEndLoopExpDtl]
(
[SPID] [bigint] NOT NULL CONSTRAINT [DF__MthEndLoop__SPID__43B31C14] DEFAULT (@@spid),
[wRowID] [bigint] NOT NULL,
[wRID] [bigint] NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wFxRate] [numeric] (12, 6) NULL,
[wExpShare] [numeric] (18, 4) NULL,
[wExpNonShare] [numeric] (18, 4) NULL,
[wExpShareSettle] [numeric] (18, 4) NULL,
[wExpNonShareSettle] [numeric] (18, 4) NULL,
[wDrinkGrp] [int] NULL,
[wExpGroup] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wLocationGrp] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wExpTypeDeductPriority] [smallint] NULL,
[wType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wRateType] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
CONSTRAINT [PK_MthEndLoopExpDtl] PRIMARY KEY NONCLUSTERED  ([SPID], [wRowID])
)
WITH
(
MEMORY_OPTIMIZED = ON,
DURABILITY = SCHEMA_ONLY
)
GO

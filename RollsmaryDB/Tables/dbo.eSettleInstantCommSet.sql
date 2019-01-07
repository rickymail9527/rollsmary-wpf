CREATE TABLE [dbo].[eSettleInstantCommSet]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wCompNo] [int] NOT NULL CONSTRAINT [DF_eSettleInstantCommSet_wCompNo] DEFAULT ((0)),
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eSettleInstantCommSet_wCageCodeIn] DEFAULT (''),
[wLineGrp] [nvarchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eSettleInstantCommSet_wLineGrp] DEFAULT (''),
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eSettleInstantCommSet_wAgentCodeIn] DEFAULT (''),
[wSettleType] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eSettleInstantCommSet_wSettleType] DEFAULT ('I'),
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eSettleInstantCommSet_wCurrCode] DEFAULT (''),
[wChipCode] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eSettleInstantCommSet_wChipCode] DEFAULT (''),
[wPlayType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eSettleInstantCommSet_wPlayType] DEFAULT (''),
[wCommRate_C] [numeric] (9, 4) NOT NULL CONSTRAINT [DF_eSettleInstantCommSet_wCommRate_C] DEFAULT ((0)),
[wCommRate_S] [numeric] (9, 4) NOT NULL CONSTRAINT [DF_eSettleInstantCommSet_wCommRate_S] DEFAULT ((0)),
[wCommRate_I] [numeric] (9, 4) NOT NULL CONSTRAINT [DF_eSettleInstantCommSet_wCommRate_I] DEFAULT ((0)),
[wCommRate_CI] [numeric] (9, 4) NOT NULL CONSTRAINT [DF_eSettleInstantCommSet_wCommRate_CI] DEFAULT ((0)),
[wCommRate_MI] [numeric] (9, 4) NOT NULL CONSTRAINT [DF_eSettleInstantCommSet_wCommRate_MI] DEFAULT ((0)),
[wDrinkRate_C] [numeric] (9, 4) NOT NULL CONSTRAINT [DF_eSettleInstantCommSet_wDrinkRate_C] DEFAULT ((0)),
[wDrinkRate_S] [numeric] (9, 4) NOT NULL CONSTRAINT [DF_eSettleInstantCommSet_wDrinkRate_S] DEFAULT ((0)),
[wDrinkRate_I] [numeric] (9, 4) NOT NULL CONSTRAINT [DF_eSettleInstantCommSet_wDrinkRate_I] DEFAULT ((0)),
[wDrinkRate_CI] [numeric] (9, 4) NOT NULL CONSTRAINT [DF_eSettleInstantCommSet_wDrinkRate_CI] DEFAULT ((0)),
[wDrinkRate_MI] [numeric] (9, 4) NOT NULL CONSTRAINT [DF_eSettleInstantCommSet_wDrinkRate_MI] DEFAULT ((0)),
[wType] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eSettleInstantCommSet_wType] DEFAULT ('I'),
[wStatus] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eSettleInstantCommSet_wStatus] DEFAULT ('O'),
[wHaveMthInstant] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eSettleInstantCommSet_wHaveMthInstant] DEFAULT ('N'),
[wHavePoint] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eSettleInstantCommSet_wHavePoint] DEFAULT ('N'),
[wUpdBy] [bigint] NOT NULL CONSTRAINT [DF_eSettleInstantCommSet_wUpdBy] DEFAULT ((1000000000)),
[wUpdDt] [datetime2] NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eSettleInstantCommSet] ADD CONSTRAINT [PK_eSettleInstantCommSet] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
EXEC sp_addextendedproperty N'MS_Description', N'I - 即出 / MI - 月結即出', 'SCHEMA', N'dbo', 'TABLE', N'eSettleInstantCommSet', 'COLUMN', N'wSettleType'
GO
EXEC sp_addextendedproperty N'MS_Description', N'D - 預設 / I - 個人', 'SCHEMA', N'dbo', 'TABLE', N'eSettleInstantCommSet', 'COLUMN', N'wType'
GO

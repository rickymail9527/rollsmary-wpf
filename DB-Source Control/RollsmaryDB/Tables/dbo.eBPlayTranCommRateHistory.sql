CREATE TABLE [dbo].[eBPlayTranCommRateHistory]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wRefNo] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eBPlayTranCommRateHistory_wRefNo] DEFAULT (''),
[wCommRateFrom] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eBPlayTranCommRateHistory_wCommRateFrom] DEFAULT ((0)),
[wCommRateTo] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eBPlayTranCommRateHistory_wCommRateTo] DEFAULT ((0)),
[wDrinkRateFrom] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eBPlayTranCommRateHistory_wDrinkRateFrom] DEFAULT ((0)),
[wDrinkRateTo] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eBPlayTranCommRateHistory_wDrinkRateTo] DEFAULT ((0)),
[wUpdBy] [bigint] NOT NULL CONSTRAINT [DF_eBPlayTranCommRateHistory_wUpdBy] DEFAULT ((0)),
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF_eBPlayTranCommRateHistory_wUpdDt] DEFAULT ([dbo].[fnUTC8Now]()),
[wRewardCommRateFrom] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eBPlayTranCommRateHistory_wDrinkRateFrom1] DEFAULT ((0)),
[wRewardCommRateTo] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eBPlayTranCommRateHistory_wDrinkRateTo1] DEFAULT ((0))
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eBPlayTranCommRateHistory] ADD CONSTRAINT [PK_eBPlayTranCommRateHistory] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

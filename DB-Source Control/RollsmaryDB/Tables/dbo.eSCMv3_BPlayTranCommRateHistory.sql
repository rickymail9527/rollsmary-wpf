CREATE TABLE [dbo].[eSCMv3_BPlayTranCommRateHistory]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wRefNo] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eSCMv3_BPlayTranCommRateHistory_wRefNo] DEFAULT (''),
[wCommRateFrom] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eSCMv3_BPlayTranCommRateHistory_wCommRateFrom] DEFAULT ((0)),
[wCommRateTo] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eSCMv3_BPlayTranCommRateHistory_wCommRateTo] DEFAULT ((0)),
[wDrinkRateFrom] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eSCMv3_BPlayTranCommRateHistory_wDrinkRateFrom] DEFAULT ((0)),
[wDrinkRateTo] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eSCMv3_BPlayTranCommRateHistory_wDrinkRateTo] DEFAULT ((0)),
[wUpdBy] [bigint] NOT NULL CONSTRAINT [DF_eSCMv3_BPlayTranCommRateHistory_wUpdBy] DEFAULT ((0)),
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF_eSCMv3_BPlayTranCommRateHistory_wUpdDt] DEFAULT ([dbo].[fnUTC8Now]()),
[wRewardCommRateFrom] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eSCMv3_BPlayTranCommRateHistory_wDrinkRateFrom1] DEFAULT ((0)),
[wRewardCommRateTo] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eSCMv3_BPlayTranCommRateHistory_wDrinkRateTo1] DEFAULT ((0)),
[wRefBPlayNo] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eSCMv3_BPlayTranCommRateHistory_wRefBPlayNo] DEFAULT ('')
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eSCMv3_BPlayTranCommRateHistory] ADD CONSTRAINT [PK_eSCMv3_BPlayTranCommRateHistory] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

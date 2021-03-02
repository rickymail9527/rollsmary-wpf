CREATE TABLE [dbo].[mAgentBalRollingMth]
(
[wYearMth] [char] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCompNo] [int] NOT NULL,
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRolling] [numeric] (22, 4) NOT NULL CONSTRAINT [DF__mAgentBal__wRoll__644F666F] DEFAULT ((0)),
[wRollingHKD] [numeric] (22, 4) NOT NULL CONSTRAINT [DF__mAgentBal__wRoll__65438AA8] DEFAULT ((0)),
[wRollingKey] [numeric] (22, 4) NOT NULL CONSTRAINT [DF__mAgentBal__wRoll__6637AEE1] DEFAULT ((0)),
[wRollingKeyHKD] [numeric] (22, 4) NOT NULL CONSTRAINT [DF__mAgentBal__wRoll__672BD31A] DEFAULT ((0)),
[wRollingClosed] [numeric] (22, 4) NOT NULL CONSTRAINT [DF__mAgentBal__wRoll__681FF753] DEFAULT ((0)),
[wRollingClosedHKD] [numeric] (22, 4) NOT NULL CONSTRAINT [DF__mAgentBal__wRoll__69141B8C] DEFAULT ((0)),
[wRollingInstantSettled] [numeric] (22, 4) NOT NULL CONSTRAINT [DF__mAgentBal__wRoll__6A083FC5] DEFAULT ((0)),
[wRollingInstantSettledHKD] [numeric] (22, 4) NOT NULL CONSTRAINT [DF__mAgentBal__wRoll__6AFC63FE] DEFAULT ((0)),
[wRollingBPlay] [numeric] (22, 4) NOT NULL CONSTRAINT [DF__mAgentBal__wRoll__6BF08837] DEFAULT ((0)),
[wRollingBPlayHKD] [numeric] (22, 4) NOT NULL CONSTRAINT [DF__mAgentBal__wRoll__6CE4AC70] DEFAULT ((0)),
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__mAgentBal__wUpdD__6DD8D0A9] DEFAULT ([dbo].[fnUTC8Now]()),
[wRollingInstantSettledBPlay] [numeric] (22, 4) NOT NULL CONSTRAINT [DF_mAgentBalRollingMth_wRollingInstantSettled1] DEFAULT ((0)),
[wRollingInstantSettledBPlayHKD] [numeric] (22, 4) NOT NULL CONSTRAINT [DF_mAgentBalRollingMth_wRollingInstantSettledBPlay1] DEFAULT ((0)),
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mAgentBalRollingMth_wCageCodeIn] DEFAULT ('')
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mAgentBalRollingMth] ADD CONSTRAINT [PK_mAgentBalRollingMth] PRIMARY KEY CLUSTERED  ([wYearMth], [wAgentCodeIn], [wCompNo], [wCurrCode], [wCageCodeIn]) ON [OLTP_DFG]
GO

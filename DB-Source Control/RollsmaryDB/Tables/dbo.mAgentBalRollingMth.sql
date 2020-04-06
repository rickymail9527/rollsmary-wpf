CREATE TABLE [dbo].[mAgentBalRollingMth]
(
[wYearMth] [char] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCompNo] [int] NOT NULL,
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRolling] [numeric] (22, 4) NOT NULL CONSTRAINT [DF__mAgentBal__wRoll__6DF7358C] DEFAULT ((0)),
[wRollingHKD] [numeric] (22, 4) NOT NULL CONSTRAINT [DF__mAgentBal__wRoll__6EEB59C5] DEFAULT ((0)),
[wRollingKey] [numeric] (22, 4) NOT NULL CONSTRAINT [DF__mAgentBal__wRoll__6FDF7DFE] DEFAULT ((0)),
[wRollingKeyHKD] [numeric] (22, 4) NOT NULL CONSTRAINT [DF__mAgentBal__wRoll__70D3A237] DEFAULT ((0)),
[wRollingClosed] [numeric] (22, 4) NOT NULL CONSTRAINT [DF__mAgentBal__wRoll__71C7C670] DEFAULT ((0)),
[wRollingClosedHKD] [numeric] (22, 4) NOT NULL CONSTRAINT [DF__mAgentBal__wRoll__72BBEAA9] DEFAULT ((0)),
[wRollingInstantSettled] [numeric] (22, 4) NOT NULL CONSTRAINT [DF__mAgentBal__wRoll__73B00EE2] DEFAULT ((0)),
[wRollingInstantSettledHKD] [numeric] (22, 4) NOT NULL CONSTRAINT [DF__mAgentBal__wRoll__74A4331B] DEFAULT ((0)),
[wRollingBPlay] [numeric] (22, 4) NOT NULL CONSTRAINT [DF__mAgentBal__wRoll__75985754] DEFAULT ((0)),
[wRollingBPlayHKD] [numeric] (22, 4) NOT NULL CONSTRAINT [DF__mAgentBal__wRoll__768C7B8D] DEFAULT ((0)),
[wRollingInstantSettledBPlay] [numeric] (22, 4) NOT NULL CONSTRAINT [DF_mAgentBalRollingMth_wRollingInstantSettled1] DEFAULT ((0)),
[wRollingInstantSettledBPlayHKD] [numeric] (22, 4) NOT NULL CONSTRAINT [DF_mAgentBalRollingMth_wRollingInstantSettledBPlay1] DEFAULT ((0)),
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__mAgentBal__wUpdD__77809FC6] DEFAULT ([dbo].[fnUTC8Now]()),
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mAgentBalRollingMth_wCageCodeIn] DEFAULT ('')
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[mAgentBalRollingMth] ADD CONSTRAINT [PK_mAgentBalRollingMth] PRIMARY KEY CLUSTERED  ([wYearMth], [wAgentCodeIn], [wCompNo], [wCurrCode], [wCageCodeIn]) ON [PRIMARY]
GO

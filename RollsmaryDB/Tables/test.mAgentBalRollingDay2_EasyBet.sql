CREATE TABLE [test].[mAgentBalRollingDay2_EasyBet]
(
[wDate] [date] NOT NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCompNo] [int] NOT NULL,
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wYearMth] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wEasyBetAPlay] [numeric] (22, 4) NOT NULL,
[wEasyBetAPlayHKD] [numeric] (22, 4) NOT NULL,
[wEasyBetBPlay] [numeric] (22, 4) NOT NULL,
[wEasyBetBPlayHKD] [numeric] (22, 4) NOT NULL
) ON [PRIMARY]
GO
ALTER TABLE [test].[mAgentBalRollingDay2_EasyBet] ADD CONSTRAINT [pk_mAgentBalRollingDay2_EasyBet] PRIMARY KEY CLUSTERED  ([wDate], [wAgentCodeIn], [wCompNo], [wCageCodeIn], [wCurrCode], [wYearMth]) ON [PRIMARY]
GO

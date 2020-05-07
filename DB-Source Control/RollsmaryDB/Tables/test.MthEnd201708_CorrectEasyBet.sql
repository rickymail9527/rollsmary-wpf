CREATE TABLE [test].[MthEnd201708_CorrectEasyBet]
(
[wID] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wRoll_S] [numeric] (18, 4) NULL,
[wRoll_MI] [numeric] (18, 4) NULL,
[wRoll_C] [numeric] (18, 4) NULL,
[wRoll_I] [numeric] (18, 4) NULL,
[wRoll_CI] [numeric] (18, 4) NULL,
[wTelbSessionID] [bigint] NULL,
[wWinLoss] [numeric] (18, 4) NULL,
[wAgentCode] [nvarchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wAgentCode_Old] [nvarchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [OLTP_DFG]
GO

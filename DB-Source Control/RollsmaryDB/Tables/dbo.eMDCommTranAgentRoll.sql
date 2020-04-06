CREATE TABLE [dbo].[eMDCommTranAgentRoll]
(
[wRowID] [bigint] NOT NULL,
[wUsrRiD] [bigint] NOT NULL,
[wTeamRID] [bigint] NOT NULL,
[wLvlAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wLocation] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wYearMth] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wType] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wWinLossType] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wSourceType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRollAmt] [numeric] (22, 4) NOT NULL,
[wRollAmtHKD] [numeric] (22, 4) NOT NULL,
[wRollComm] [numeric] (22, 4) NOT NULL,
[wIsMiss] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL
) ON [OLTP_DFG]
GO

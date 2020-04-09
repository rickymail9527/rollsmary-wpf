CREATE TABLE [dbo].[eSettleTranPokerComm]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL,
[wPokerDate] [date] NOT NULL,
[wYearMth] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wUpLvlAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wTotalCashAmt] [numeric] (18, 4) NOT NULL,
[wTotalIOUAmt] [numeric] (18, 4) NOT NULL,
[wTotalCashCommAmt] [numeric] (18, 4) NOT NULL,
[wTotalIOUCommAmt] [numeric] (18, 4) NOT NULL,
[wCashCommRate] [numeric] (12, 6) NOT NULL,
[wIOUCommRate] [numeric] (12, 6) NOT NULL,
[wIOURefNo] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCurDateTime] [datetime2] NULL,
[wUpdBy] [bigint] NULL,
[wUpdDt] [datetime2] NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eSettleTranPokerComm] ADD CONSTRAINT [PK_eSettleTranPokerComm] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [PI_SettleTranPokerComm01] ON [dbo].[eSettleTranPokerComm] ([wYearMth]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_SettleTranPokerComm02] ON [dbo].[eSettleTranPokerComm] ([wYearMth], [wAgentCodeIn], [wUpLvlAgentCodeIn]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO

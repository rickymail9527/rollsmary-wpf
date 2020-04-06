CREATE TABLE [telb].[eEasyBetGameBal]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wCompNo] [int] NOT NULL,
[wSessionID] [bigint] NOT NULL,
[wCapital] [numeric] (18, 4) NOT NULL,
[wWinLoss] [numeric] (18, 4) NOT NULL,
[wCredit] [numeric] (18, 4) NOT NULL,
[wNRefCapital] [numeric] (18, 4) NOT NULL,
[wNRefWinLoss] [numeric] (18, 4) NOT NULL,
[wNRefCredit] [numeric] (18, 4) NOT NULL,
[wFundOutCapital] [numeric] (18, 4) NOT NULL,
[wFundOutWinLoss] [numeric] (18, 4) NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [telb].[eEasyBetGameBal] ADD CONSTRAINT [PK_eEasyBetGameBal] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [PI_eEasyBetGameBal01] ON [telb].[eEasyBetGameBal] ([wCompNo], [wSessionID]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO

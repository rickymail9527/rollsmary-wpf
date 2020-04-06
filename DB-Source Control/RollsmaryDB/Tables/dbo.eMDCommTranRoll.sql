CREATE TABLE [dbo].[eMDCommTranRoll]
(
[RowID] [bigint] NOT NULL,
[wYear] [varchar] (4) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wMonth] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wUsrRID] [bigint] NOT NULL,
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wLocation] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wType] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wWinLossType] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRollCashAmt] [numeric] (22, 4) NOT NULL CONSTRAINT [DF_eMDCommTranRoll_wRollCashAmt] DEFAULT ((0)),
[wRollIOUAmt] [numeric] (22, 4) NOT NULL CONSTRAINT [DF_eMDCommTranRoll_wRollIOUAmt] DEFAULT ((0)),
[wRollCashAmtHKD] [numeric] (22, 4) NOT NULL CONSTRAINT [DF_eMDCommTranRoll_wRollCashAmtHKD] DEFAULT ((0)),
[wRollIOUAmtHKD] [numeric] (22, 4) NOT NULL CONSTRAINT [DF_eMDCommTranRoll_wRollIOUAmtHKD] DEFAULT ((0)),
[wRollCashCommAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eMDCommTranRoll_wRollCashCommAmt] DEFAULT ((0)),
[wRollIOUCommAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eMDCommTranRoll_wRollIOUCommAmt] DEFAULT ((0)),
[wMiss_RollCashAmtHKD] [numeric] (22, 4) NOT NULL CONSTRAINT [DF_eMDCommTranRoll_wMiss_RollCashAmtHKD] DEFAULT ((0)),
[wMiss_RollIOUAmtHKD] [numeric] (22, 4) NOT NULL CONSTRAINT [DF_eMDCommTranRoll_wMiss_RollIOUAmtHKD] DEFAULT ((0))
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eMDCommTranRoll] ADD CONSTRAINT [PK_eMDCommTranRoll] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

CREATE TABLE [dbo].[EasyBetGameHistory]
(
[wRowID] [bigint] NULL,
[wSessionID] [int] NULL,
[wBetRecID] [bigint] NULL,
[wCreditTranNo] [bigint] NULL,
[wTranTypeCD] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wTranDate] [datetime] NULL,
[wBetAmt] [numeric] (19, 4) NULL,
[wBetResult] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wWinAmt] [numeric] (19, 4) NULL,
[wTranAmt] [numeric] (19, 4) NULL,
[wBalBf] [numeric] (19, 4) NULL,
[wBalAmt] [numeric] (19, 4) NULL,
[wNRefTranAmt] [numeric] (19, 4) NULL,
[wNRefBalBf] [numeric] (19, 4) NULL,
[wNRefBalAmt] [numeric] (19, 4) NULL,
[wZoneCD] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wStatus] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wRollexStaffRowID] [bigint] NULL,
[wRollexFundIOLongRowID] [bigint] NULL,
[wFundIORowID] [int] NULL,
[wZoneChipCDRollexTranID] [bigint] NULL
) ON [OLTP_DFG]
GO

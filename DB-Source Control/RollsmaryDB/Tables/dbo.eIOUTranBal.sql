CREATE TABLE [dbo].[eIOUTranBal]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wCurDateTime] [datetime2] NOT NULL,
[wDate] [date] NOT NULL,
[wShift] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wYearMth] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wIOUType] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wReferRid] [bigint] NOT NULL,
[wTranType] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAmount] [numeric] (18, 4) NOT NULL,
[wFxRate] [numeric] (12, 6) NOT NULL,
[wTotIOUAmtHKD] [numeric] (18, 4) NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eIOUTranBal] ADD CONSTRAINT [PK_eIOUTranBal] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

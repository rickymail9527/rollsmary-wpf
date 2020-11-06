CREATE TABLE [dbo].[eAccountingIncome]
(
[RowID] [bigint] NOT NULL,
[wAccountingIncomeItemRid] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL,
[wYearMth] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAmt] [numeric] (18, 6) NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAccountingSalary_wStatus] DEFAULT ('A'),
[wCrtBy] [bigint] NOT NULL,
[wCrtDt] [datetime2] NOT NULL,
[wUpdby] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eAccountingIncome] ADD CONSTRAINT [PK_eAccountingIncome] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

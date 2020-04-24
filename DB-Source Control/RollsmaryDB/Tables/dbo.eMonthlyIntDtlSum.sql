CREATE TABLE [dbo].[eMonthlyIntDtlSum]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eMonthlyIntDtlSum_wAgentCodeIn] DEFAULT (''),
[wYearMth] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eMonthlyIntDtlSum_wYearMth] DEFAULT (''),
[wCompNo] [int] NOT NULL CONSTRAINT [DF_eMonthlyIntDtlSum_wCompNo] DEFAULT ((0)),
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eMonthlyIntDtlSum_wCageCodeIn] DEFAULT (''),
[wTranType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eMonthlyIntDtlSum_wTranType] DEFAULT (''),
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eMonthlyIntDtlSum_wCurrCode] DEFAULT (''),
[wInterest] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eMonthlyIntDtlSum_wComm] DEFAULT ((0)),
[wPoint] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eMonthlyIntDtlSum_wPoint] DEFAULT ((0)),
[wDeductAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eMonthlyIntDtlSum_wExpense] DEFAULT ((0)),
[wSettleCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eMonthlyIntDtlSum_wSettleCurrCode] DEFAULT (''),
[wFxRate] [numeric] (9, 6) NOT NULL CONSTRAINT [DF_eMonthlyIntDtlSum_wFxRate] DEFAULT ((0)),
[wRemark] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eMonthlyIntDtlSum_wRemark] DEFAULT (''),
[wCurDateTime] [datetime2] NOT NULL,
[wRefNo] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eMonthlyIntDtlSum_wGuid] DEFAULT (''),
[wBFSettleRid] [bigint] NOT NULL CONSTRAINT [DF_eMonthlyIntDtlSum_wBFSettleRid] DEFAULT ((0)),
[wDrinkGrp] [int] NOT NULL CONSTRAINT [DF_eMonthlyIntDtlSum_wDrinkGrp] DEFAULT ((0)),
[wProcessType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRelateKey] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eMonthlyIntDtlSum] ADD CONSTRAINT [PK_eMonthlyIntDtlSum] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

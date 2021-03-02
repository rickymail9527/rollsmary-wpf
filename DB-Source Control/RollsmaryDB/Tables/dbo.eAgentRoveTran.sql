CREATE TABLE [dbo].[eAgentRoveTran]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wCompNo] [int] NOT NULL,
[wCustomerRID] [bigint] NULL,
[wCurDateTime] [datetime2] NULL CONSTRAINT [DF__eAgentRov__wCurD__1764F621] DEFAULT ([dbo].[fnUTC8Now]()),
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wSalesOfNNChips] [numeric] (18, 4) NULL,
[wFrontMoneyDeposit] [numeric] (18, 4) NULL,
[wRepayment] [numeric] (18, 4) NULL,
[wOtherInflow] [numeric] (18, 4) NULL,
[wOtherInflowDesc] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wRedemptionOfNNChips] [numeric] (18, 4) NULL,
[wFrontMoneyWithdrawal] [numeric] (18, 4) NULL,
[wGrantingOfGamingCredit] [numeric] (18, 4) NULL,
[wTableVerifiedWinnings] [numeric] (18, 4) NULL,
[wOtherOutflow] [numeric] (18, 4) NULL,
[wOtherOutflowDesc] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wRemark] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wVouNo] [nvarchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wPayeeOnCheque] [nvarchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wUpdBy] [bigint] NULL,
[wUpdDt] [datetime2] NULL CONSTRAINT [DF__eAgentRov__wUpdD__18591A5A] DEFAULT ([dbo].[fnUTC8Now]()),
[wAuthBy] [bigint] NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eAgentRoveTran] ADD CONSTRAINT [PK_eAgentRoveTran] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

CREATE TABLE [dbo].[mForeignGameSiteDtl]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wForeignGameSiteRID] [bigint] NOT NULL,
[wType] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wValueFrom] [numeric] (18, 4) NULL CONSTRAINT [DF__mForeignG__wValu__72687B9C] DEFAULT ((0)),
[wValueTo] [numeric] (18, 4) NULL CONSTRAINT [DF__mForeignG__wValu__735C9FD5] DEFAULT ((0)),
[wCommRate_Cash] [numeric] (18, 4) NULL CONSTRAINT [DF__mForeignG__wComm__7450C40E] DEFAULT ((0)),
[wDrinkRate_Cash] [numeric] (18, 4) NULL CONSTRAINT [DF__mForeignG__wDrin__7544E847] DEFAULT ((0)),
[wCommRate_IOU] [numeric] (18, 4) NULL CONSTRAINT [DF__mForeignG__wComm__76390C80] DEFAULT ((0)),
[wDrinkRate_IOU] [numeric] (18, 4) NULL CONSTRAINT [DF__mForeignG__wDrin__772D30B9] DEFAULT ((0)),
[wExtraCommRate] [numeric] (18, 4) NULL CONSTRAINT [DF__mForeignG__wExtr__782154F2] DEFAULT ((0)),
[wExtraCond_RollTimesCheckIn] [numeric] (18, 4) NULL CONSTRAINT [DF__mForeignG__wExtr__7915792B] DEFAULT ((0)),
[wTotalLossFrom] [numeric] (18, 4) NULL CONSTRAINT [DF__mForeignG__wTota__7A099D64] DEFAULT ((0)),
[wTotalLossTo] [numeric] (18, 4) NULL CONSTRAINT [DF__mForeignG__wTota__7AFDC19D] DEFAULT ((0)),
[wDiscountRebateRate] [numeric] (18, 4) NULL CONSTRAINT [DF__mForeignG__wDisc__7BF1E5D6] DEFAULT ((0)),
[wExtraDiscountRebateRate] [numeric] (18, 4) NULL CONSTRAINT [DF__mForeignG__wExtr__7CE60A0F] DEFAULT ((0)),
[wExtraCond_CreditDay] [int] NULL CONSTRAINT [DF__mForeignG__wExtr__7DDA2E48] DEFAULT ((0)),
[wExtraCond_TotalLossFrom] [numeric] (18, 4) NULL CONSTRAINT [DF__mForeignG__wExtr__7ECE5281] DEFAULT ((0)),
[wExtraCond_TotalLossTo] [numeric] (18, 4) NULL CONSTRAINT [DF__mForeignG__wExtr__7FC276BA] DEFAULT ((0)),
[wRemark] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCreateDateTime] [datetime2] NULL,
[wTerminatedDateTime] [datetime2] NULL,
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__mForeignG__wUpdD__00B69AF3] DEFAULT ([dbo].[fnUTC8Now]()),
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCapitalFxRate] [numeric] (12, 6) NOT NULL CONSTRAINT [DF__mForeignG__wCapi__01AABF2C] DEFAULT ((1)),
[wCapitalFxRateDiv] [numeric] (12, 6) NOT NULL CONSTRAINT [DF__mForeignG__wCapi__029EE365] DEFAULT ((1))
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mForeignGameSiteDtl] ADD CONSTRAINT [PK_mForeignGameSiteDtl] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

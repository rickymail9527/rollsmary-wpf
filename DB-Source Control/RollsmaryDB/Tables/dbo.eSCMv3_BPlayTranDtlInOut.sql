CREATE TABLE [dbo].[eSCMv3_BPlayTranDtlInOut]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wBPlayTranDtlRID] [bigint] NULL,
[wCurDateTime] [datetime2] NOT NULL CONSTRAINT [DF__eSCMv3_BP__wCurD__675B7FAD] DEFAULT ([dbo].[fnUTC8Now]()),
[wInOutType] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAmount] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eSCMv3_BPlayTranDtlInOut_wAmount] DEFAULT ((0)),
[wCustFxRate] [numeric] (12, 6) NULL CONSTRAINT [DF_eSCMv3_BPlayTranDtlInOut_wCustFxRate] DEFAULT ((1)),
[wCustFxRateDiv] [numeric] (12, 6) NULL CONSTRAINT [DF_eSCMv3_BPlayTranDtlInOut_wCustFxRateDiv] DEFAULT ((1)),
[wCustToCompFxRate] [numeric] (12, 6) NULL CONSTRAINT [DF_eSCMv3_BPlayTranDtlInOut_wCustToCompFxRate] DEFAULT ((1)),
[wCustToCompFxRateDiv] [numeric] (12, 6) NULL CONSTRAINT [DF_eSCMv3_BPlayTranDtlInOut_wCustToCompFxRateDiv] DEFAULT ((1)),
[wRemark] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__eSCMv3_BP__wUpdD__6D145903] DEFAULT ([dbo].[fnUTC8Now]()),
[wCustomerRID] [bigint] NULL,
[wCustExtID] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCustExtName] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wRefNo] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eSCMv3_BPlayTranDtlInOut_wForeignTourNo] DEFAULT (''),
[wCustName] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCustToBPlaySiteFxRate] [numeric] (12, 6) NULL CONSTRAINT [DF_eSCMv3_BPlayTranDtlInOut_wCustToForeignSiteFxRate] DEFAULT ((1)),
[wCustToBPlaySiteFxRateDiv] [numeric] (12, 6) NULL CONSTRAINT [DF_eSCMv3_BPlayTranDtlInOut_wCustToForeignSiteFxRateDiv] DEFAULT ((1)),
[wExpType] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eSCMv3_BPlayTranDtlInOut] ADD CONSTRAINT [PK_eSCMv3_BPlayTranDtlInOut] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

CREATE TABLE [dbo].[eBPlayTranDtlInOut]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wBPlayTranDtlRID] [bigint] NULL,
[wCurDateTime] [datetime2] NOT NULL CONSTRAINT [DF__eBPlayTra__wCurD__15E6C203] DEFAULT ([dbo].[fnUTC8Now]()),
[wInOutType] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAmount] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eBPlayTra__wAmou__16DAE63C] DEFAULT ((0)),
[wCustFxRate] [numeric] (12, 6) NULL CONSTRAINT [DF__eBPlayTra__wCust__17CF0A75] DEFAULT ((1)),
[wCustFxRateDiv] [numeric] (12, 6) NULL CONSTRAINT [DF__eBPlayTra__wCust__18C32EAE] DEFAULT ((1)),
[wCustToCompFxRate] [numeric] (12, 6) NULL CONSTRAINT [DF__eBPlayTra__wCust__19B752E7] DEFAULT ((1)),
[wCustToCompFxRateDiv] [numeric] (12, 6) NULL CONSTRAINT [DF__eBPlayTra__wCust__1AAB7720] DEFAULT ((1)),
[wRemark] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__eBPlayTra__wUpdD__1B9F9B59] DEFAULT ([dbo].[fnUTC8Now]()),
[wCustomerRID] [bigint] NULL,
[wCustExtID] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCustExtName] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wRefNo] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eBPlayTra__wRefN__1C93BF92] DEFAULT (''),
[wCustName] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCustToBPlaySiteFxRate] [numeric] (12, 6) NULL CONSTRAINT [DF__eBPlayTra__wCust__1D87E3CB] DEFAULT ((1)),
[wCustToBPlaySiteFxRateDiv] [numeric] (12, 6) NULL CONSTRAINT [DF__eBPlayTra__wCust__1E7C0804] DEFAULT ((1)),
[wExpType] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eBPlayTranDtlInOut] ADD CONSTRAINT [PK_eBPlayTranDtlInOut] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

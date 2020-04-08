CREATE TABLE [dbo].[eForeignTranDtlInOut]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wForeignTranDtlRID] [bigint] NULL,
[wCurDateTime] [datetime2] NOT NULL CONSTRAINT [DF__eForeignT__wCurD__342B5201] DEFAULT ([dbo].[fnUTC8Now]()),
[wInOutType] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAmount] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eForeignT__wAmou__351F763A] DEFAULT ((0)),
[wCustFxRate] [numeric] (12, 6) NULL CONSTRAINT [DF__eForeignT__wCust__6B99EBCE] DEFAULT ((1)),
[wCustFxRateDiv] [numeric] (12, 6) NULL CONSTRAINT [DF__eForeignT__wCust__6C8E1007] DEFAULT ((1)),
[wCustToCompFxRate] [numeric] (12, 6) NULL CONSTRAINT [DF__eForeignT__wCust__6D823440] DEFAULT ((1)),
[wCustToCompFxRateDiv] [numeric] (12, 6) NULL CONSTRAINT [DF__eForeignT__wCust__6E765879] DEFAULT ((1)),
[wRemark] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__eForeignT__wUpdD__39E42B57] DEFAULT ([dbo].[fnUTC8Now]()),
[wCustomerRID] [bigint] NULL,
[wCustExtID] [nvarchar] (25) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCustExtName] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wForeignTourNo] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eForeignT__wFore__3AD84F90] DEFAULT (''),
[wCustName] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCustToForeignSiteFxRate] [numeric] (12, 6) NULL CONSTRAINT [DF_eForeignTranDtlInOut_wCustToForeignSiteFxRate] DEFAULT ((1)),
[wCustToForeignSiteFxRateDiv] [numeric] (12, 6) NULL CONSTRAINT [DF_eForeignTranDtlInOut_wCustToForeignSiteFxRateDiv] DEFAULT ((1)),
[wExpType] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [OLTP_DFG]
WITH
(
DATA_COMPRESSION = PAGE
)
GO
ALTER TABLE [dbo].[eForeignTranDtlInOut] ADD CONSTRAINT [PK_eForeignTranDtlInOut] PRIMARY KEY CLUSTERED  ([RowID]) WITH (DATA_COMPRESSION = PAGE) ON [OLTP_DFG]
GO

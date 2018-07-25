CREATE TABLE [dbo].[eFBPlayTranDtlInOut]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wFBPlayTranDtlRID] [bigint] NULL,
[wCurDateTime] [datetime2] NOT NULL CONSTRAINT [DF__eFBPlayTr__wCurD__5378497A] DEFAULT ([dbo].[fnUTC8Now]()),
[wInOutType] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAmount] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eFBPlayTranDtlInOut_wAmount] DEFAULT ((0)),
[wCustFxRate] [numeric] (12, 6) NULL CONSTRAINT [DF_eFBPlayTranDtlInOut_wCustFxRate] DEFAULT ((1)),
[wCustFxRateDiv] [numeric] (12, 6) NULL CONSTRAINT [DF_eFBPlayTranDtlInOut_wCustFxRateDiv] DEFAULT ((1)),
[wCustToCompFxRate] [numeric] (12, 6) NULL CONSTRAINT [DF_eFBPlayTranDtlInOut_wCustToCompFxRate] DEFAULT ((1)),
[wCustToCompFxRateDiv] [numeric] (12, 6) NULL CONSTRAINT [DF_eFBPlayTranDtlInOut_wCustToCompFxRateDiv] DEFAULT ((1)),
[wRemark] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__eFBPlayTr__wUpdD__546C6DB3] DEFAULT ([dbo].[fnUTC8Now]()),
[wCustomerRID] [bigint] NULL,
[wCustExtID] [nvarchar] (25) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCustExtName] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wRefNo] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eFBPlayTranDtlInOut_wForeignTourNo] DEFAULT (''),
[wCustName] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCustToFBPlaySiteFxRate] [numeric] (12, 6) NULL CONSTRAINT [DF_eFBPlayTranDtlInOut_wCustToForeignSiteFxRate] DEFAULT ((1)),
[wCustToFBPlaySiteFxRateDiv] [numeric] (12, 6) NULL CONSTRAINT [DF_eFBPlayTranDtlInOut_wCustToForeignSiteFxRateDiv] DEFAULT ((1)),
[wExpType] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[eFBPlayTranDtlInOut] ADD CONSTRAINT [PK_eFBPlayTranDtlInOut] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO

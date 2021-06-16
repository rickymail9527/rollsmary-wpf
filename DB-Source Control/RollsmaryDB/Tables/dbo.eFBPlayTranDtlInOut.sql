CREATE TABLE [dbo].[eFBPlayTranDtlInOut]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wFBPlayTranDtlRID] [bigint] NULL,
[wCurDateTime] [datetime2] NOT NULL CONSTRAINT [DF__eFBPlayTr__wCurD__36DDA17A] DEFAULT ([dbo].[fnUTC8Now]()),
[wInOutType] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAmount] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eFBPlayTr__wAmou__37D1C5B3] DEFAULT ((0)),
[wCustFxRate] [numeric] (12, 6) NULL CONSTRAINT [DF__eFBPlayTr__wCust__38C5E9EC] DEFAULT ((1)),
[wCustFxRateDiv] [numeric] (12, 6) NULL CONSTRAINT [DF__eFBPlayTr__wCust__39BA0E25] DEFAULT ((1)),
[wCustToCompFxRate] [numeric] (12, 6) NULL CONSTRAINT [DF__eFBPlayTr__wCust__3AAE325E] DEFAULT ((1)),
[wCustToCompFxRateDiv] [numeric] (12, 6) NULL CONSTRAINT [DF__eFBPlayTr__wCust__3BA25697] DEFAULT ((1)),
[wRemark] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__eFBPlayTr__wUpdD__3C967AD0] DEFAULT ([dbo].[fnUTC8Now]()),
[wCustomerRID] [bigint] NULL,
[wCustExtID] [nvarchar] (25) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCustExtName] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wRefNo] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eFBPlayTr__wRefN__3D8A9F09] DEFAULT (''),
[wCustName] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCustToFBPlaySiteFxRate] [numeric] (12, 6) NULL CONSTRAINT [DF__eFBPlayTr__wCust__3E7EC342] DEFAULT ((1)),
[wCustToFBPlaySiteFxRateDiv] [numeric] (12, 6) NULL CONSTRAINT [DF__eFBPlayTr__wCust__3F72E77B] DEFAULT ((1)),
[wExpType] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eFBPlayTranDtlInOut] ADD CONSTRAINT [PK_eFBPlayTranDtlInOut] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

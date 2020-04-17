CREATE TABLE [dbo].[eBookingTravelPackage]
(
[RowID] [bigint] NOT NULL,
[wBookingRid] [bigint] NOT NULL,
[wStartDt] [datetime2] NOT NULL,
[wEndDt] [datetime2] NOT NULL,
[wDeptCd] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wDestCd] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wPkgTypeCd] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wPaymentMethod] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCurrCode] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wExpAmt] [numeric] (18, 4) NOT NULL,
[wTotalAmt] [numeric] (18, 4) NOT NULL,
[wTotalCost] [numeric] (18, 4) NOT NULL,
[wRemark] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wBookingStatus] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wReceiptNo] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eBookingTravelPackage_wReceiptNo] DEFAULT (''),
[wSeqNo] [int] NOT NULL,
[wCrtDt] [datetime2] NOT NULL,
[wCrtBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wUnqualifiedRid] [bigint] NOT NULL CONSTRAINT [DF_eBookingTravelPackage_wUnqualifiedRid] DEFAULT ((0)),
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eBookingTravelPackage_wStatus] DEFAULT ('A'),
[wTravelAgencyRid] [bigint] NOT NULL CONSTRAINT [DF__eBookingT__wTrav__3F7150CD] DEFAULT ((-1)),
[wOrderNo] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wTravelPkgTypeRid] [bigint] NULL
) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[eBookingTravelPackage] ADD CONSTRAINT [PK_eBookingTravelPackage] PRIMARY KEY CLUSTERED  ([RowID]) ON [CRM_DATA]
GO

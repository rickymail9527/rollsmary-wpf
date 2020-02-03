CREATE TABLE [dbo].[eBookingLeading]
(
[RowID] [bigint] NOT NULL,
[wBookingRid] [bigint] NOT NULL,
[wRegion] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wOrderNo] [nvarchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wNoofPolice] [int] NOT NULL,
[wStartDt] [datetime2] NOT NULL,
[wCurrCode] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wPaymentMethod] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wReceiptNo] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eBookingLeading_wReceiptNo] DEFAULT (''),
[wExpenseAmt] [numeric] (18, 4) NOT NULL,
[wTotalAmt] [numeric] (18, 4) NOT NULL,
[wTotalCost] [numeric] (18, 4) NOT NULL,
[wRemark] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eBookingLeading_wStatus] DEFAULT ('A'),
[wSeqNo] [int] NULL,
[wCrtDt] [datetime2] NOT NULL,
[wCrtBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wTravelAgencyRid] [bigint] NOT NULL CONSTRAINT [DF_eBookingLeading_wTravelAgencyRid] DEFAULT ((-1)),
[wLang] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eBookingLeading_wLang] DEFAULT (''),
[wAdditionalExp] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eBookingLeading_wAdditionalExp] DEFAULT ((0)),
[wBookingStatus] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eBookingLeading_wBookingStatus] DEFAULT ('P'),
[wUseBlackCard] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eBookingLeading_wUseBlackCard] DEFAULT ('N'),
[wUnqualifiedRid] [bigint] NOT NULL CONSTRAINT [DF_eBookingLeading_wUnqualifiedRid] DEFAULT ((0))
) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[eBookingLeading] ADD CONSTRAINT [PK_eBookingLeading] PRIMARY KEY CLUSTERED  ([RowID]) ON [CRM_DATA]
GO
CREATE NONCLUSTERED INDEX [PI_eBookingLeading_01] ON [dbo].[eBookingLeading] ([wBookingRid], [wStatus]) ON [CRM_DATA]
GO

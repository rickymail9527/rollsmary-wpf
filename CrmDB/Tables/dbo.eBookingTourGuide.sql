CREATE TABLE [dbo].[eBookingTourGuide]
(
[RowID] [bigint] NOT NULL,
[wBookingRid] [bigint] NOT NULL,
[wRegion] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wTravelAgencyRid] [bigint] NOT NULL,
[wLang] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wOrderNo] [nvarchar] (60) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wStartDt] [datetime2] NOT NULL,
[wEndtDt] [datetime2] NOT NULL,
[wPaymentMethod] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wPeriod] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eBookingTour_wPeriod] DEFAULT (''),
[wExpenseAmt] [numeric] (18, 4) NOT NULL,
[wTotalAmt] [numeric] (18, 4) NOT NULL,
[wCost] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eBookingTour_wCost] DEFAULT ((0)),
[wAdditionalExp] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eBookingTour_wAdditionalExp] DEFAULT ((0)),
[wCurrCode] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRemark] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eBookingTourGuide_wStatus] DEFAULT ('A'),
[wBookingStatus] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eBookingTourGuide_wBookingStatus] DEFAULT ('P'),
[wReceiptNo] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eBookingTour_wReceiptNo] DEFAULT (''),
[wSeqNo] [int] NOT NULL,
[wCrtDt] [datetime2] NOT NULL,
[wCrtBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wIsUseBlackCard] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eBookingTour_wIsUseBlackCard] DEFAULT ('N'),
[wUnqualifiedRid] [bigint] NOT NULL CONSTRAINT [DF_eBookingTourGuide_wUnqualifiedRid] DEFAULT ((0))
) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[eBookingTourGuide] ADD CONSTRAINT [PK_eBookingTour1] PRIMARY KEY CLUSTERED  ([RowID]) ON [CRM_DATA]
GO
CREATE NONCLUSTERED INDEX [PI_eBookingTourGuide_01] ON [dbo].[eBookingTourGuide] ([wBookingRid]) ON [CRM_DATA]
GO

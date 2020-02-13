CREATE TABLE [dbo].[eBookingFerry]
(
[RowID] [bigint] NOT NULL,
[wBookingRid] [bigint] NOT NULL,
[wClassCd] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wTicketType] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wPaymentMethod] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRouteRid] [bigint] NOT NULL,
[wDepartDt] [datetime2] NULL,
[wCurrCode] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wExpAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eBookingFerry_wExpAmt] DEFAULT ((0)),
[wQuantity] [int] NOT NULL CONSTRAINT [DF_eBookingFerry_wQuantity] DEFAULT ((0)),
[wTotalAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eBookingFerry_wTotalAmt] DEFAULT ((0)),
[wCost] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eBookingFerry_wCost] DEFAULT ((0)),
[wRemark] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eBookingFerry_wRemark] DEFAULT (''),
[wCrtDt] [datetime2] NOT NULL,
[wCrtBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wOrderNo] [nvarchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eBookingFerry_wOrderNo] DEFAULT (''),
[wUnitAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eBookingFerry_wUnitAmt] DEFAULT ((0)),
[wSeqNo] [int] NOT NULL CONSTRAINT [DF_eBookingFerry_wSeqNo] DEFAULT ((0)),
[wTicketId] [bigint] NOT NULL CONSTRAINT [DF_eBookingFerry_wTicketId] DEFAULT ((0)),
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eBookingFerry_wStatus] DEFAULT ('A'),
[wUseBlackCard] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eBookingFerry_wUseBlackCard] DEFAULT ('N'),
[wReceiptNo] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eBookingFerry_WReceiptNo] DEFAULT (''),
[wBookingStatus] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eBookingFerry_wBookingStatus] DEFAULT ('P'),
[wWaived] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eBookingFerry_wWaived] DEFAULT ('N'),
[wUnqualifiedRid] [bigint] NOT NULL CONSTRAINT [DF_eBookingFerry_wUnqualifiedRid] DEFAULT ((0)),
[wTravelAgencyRid] [bigint] NOT NULL CONSTRAINT [DF__eBookingF__wTrav__70603799] DEFAULT ((0)),
[wURLType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eBookingF__wURLT__01EAB64E] DEFAULT (''),
[wURLAddress] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eBookingF__wURLA__02DEDA87] DEFAULT ('')
) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[eBookingFerry] ADD CONSTRAINT [PK_eBookingFerry] PRIMARY KEY CLUSTERED  ([RowID]) ON [CRM_DATA]
GO
CREATE NONCLUSTERED INDEX [PI_eBookingFerry_01] ON [dbo].[eBookingFerry] ([wBookingRid], [wDepartDt]) INCLUDE ([RowID], [wBookingStatus], [wClassCd], [wCost], [wCrtBy], [wCrtDt], [wCurrCode], [wExpAmt], [wOrderNo], [wPaymentMethod], [wQuantity], [wReceiptNo], [wRemark], [wRouteRid], [wSeqNo], [wStatus], [wTicketId], [wTicketType], [wTotalAmt], [wTravelAgencyRid], [wUnitAmt], [wUnqualifiedRid], [wUpdBy], [wUpdDt], [wUseBlackCard], [wWaived]) ON [CRM_DATA]
GO

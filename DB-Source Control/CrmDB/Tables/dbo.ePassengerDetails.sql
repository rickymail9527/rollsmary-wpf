CREATE TABLE [dbo].[ePassengerDetails]
(
[RowID] [bigint] NOT NULL,
[wBookingRid] [bigint] NOT NULL,
[wCheckInServiceBookingRid] [bigint] NOT NULL CONSTRAINT [DF_ePassengerInfo_wCheckInServiceBookingRid] DEFAULT ((0)),
[wAirTicketGroupBookingRid] [bigint] NOT NULL CONSTRAINT [DF_ePassengerInfo_wAirTicketGroupBookingRid] DEFAULT ((0)),
[wAirTicketBookingRid] [bigint] NOT NULL CONSTRAINT [DF_ePassengerInfo_wAirTicketBookingRid] DEFAULT ((0)),
[wCasinoCardRid] [bigint] NOT NULL CONSTRAINT [DF_ePassengerDetails_wCasinoCardRid] DEFAULT ((-1)),
[wRoomBookingRid] [bigint] NOT NULL CONSTRAINT [DF_ePassengerDetails_wRoomBookingRid] DEFAULT ((-1)),
[wClientTicketNo] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_ePassengerInfo_wClientTicketNo] DEFAULT (''),
[wAirlineId] [nvarchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_ePassengerInfo_wAirlineId] DEFAULT (''),
[wDepartFlightNo] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_ePassengerInfo_wDepartFlightNo] DEFAULT (''),
[wTakeOffDt] [datetime2] NOT NULL CONSTRAINT [DF_ePassengerInfo_wTakeOffDt] DEFAULT (getdate()),
[wDestination] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_ePassengerInfo_wDestination] DEFAULT (''),
[wPrivatePlaneBookingId] [bigint] NOT NULL CONSTRAINT [DF_ePassengerInfo_wPrivatePlaneBookingId] DEFAULT ((0)),
[wClientBookingId] [bigint] NOT NULL CONSTRAINT [DF_ePassengerInfo_wClientBookingId] DEFAULT ((0)),
[wRequesterAcc] [bigint] NOT NULL CONSTRAINT [DF_ePassengerInfo_wRequesterAcc] DEFAULT ((0)),
[wPersonRid] [bigint] NOT NULL CONSTRAINT [DF_ePassengerInfo_wPersonRid] DEFAULT ((0)),
[wPersonTravelDocRid] [bigint] NOT NULL CONSTRAINT [DF__ePassenge__wPers__2959892A] DEFAULT ((0)),
[wRemark] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_ePassengerInfo_wRemark] DEFAULT (''),
[wStatus] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_ePassengerInfo_wStatus] DEFAULT ('P'),
[wCrtBy] [bigint] NOT NULL CONSTRAINT [DF_ePassengerInfo_wCrtBy] DEFAULT ((0)),
[wCrtDt] [datetime2] NOT NULL CONSTRAINT [DF_ePassengerInfo_wCrtDt] DEFAULT (getdate()),
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF_ePassengerInfo_wUpdDt] DEFAULT (getdate()),
[wUpdBy] [bigint] NOT NULL CONSTRAINT [DF_ePassengerInfo_wUpdBy] DEFAULT ((0)),
[wType] [varchar] (25) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_ePassengerInfo_wType] DEFAULT (''),
[wIsValidDateLessThanSixMnth] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__ePassenge__wIsValidDateLessThanSixMnth] DEFAULT ('N'),
[wRefRid] [bigint] NOT NULL CONSTRAINT [DF__ePassenge__wRefRid] DEFAULT ((-1)),
[wApplicationType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__ePassenge__wApplicationType] DEFAULT (''),
[wApplicationStatus] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__ePassenge__wApplicationStatus] DEFAULT (''),
[wAmount] [numeric] (18, 4) NULL CONSTRAINT [DF__ePassenge__wAmount] DEFAULT ((0)),
[wCost] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_ePassengerDetails_wCost] DEFAULT ((0)),
[wSeqNo] [int] NULL CONSTRAINT [DF__ePassenge__wSeqNo] DEFAULT ((-1)),
[wCancelDebitDt] [datetime2] NULL,
[wCancelReasonCd] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF_ePassengerDetails_wCancelReasonCd] DEFAULT (' '),
[wCancelBy] [bigint] NULL,
[wCancelDt] [datetime2] NULL,
[wPassengerBookingStatus] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_ePassengerDetails_wPassengerBookingStatus] DEFAULT ('P'),
[wChangeOrderCount] [int] NOT NULL CONSTRAINT [DF_ePassengerDetails_wChangeOrderCount] DEFAULT ((0)),
[wIsWaiting] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_ePassengerDetails_wIsWaiting] DEFAULT ('N'),
[wRouteRid] [bigint] NOT NULL CONSTRAINT [DF_ePassengerDetails_wRouteRid] DEFAULT ((-1)),
[wOrderNo] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_ePassengerDetails_wOrderNo] DEFAULT (''),
[wExpiryDt] [datetime2] NOT NULL CONSTRAINT [DF_eHotelChange_wExpiryDt] DEFAULT ('0001-01-01 00:00:00.0000000'),
[wOtherReason] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_ePassengerDetails_wOtherReason] DEFAULT ('')
) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[ePassengerDetails] ADD CONSTRAINT [PK_ePassengerDetails] PRIMARY KEY CLUSTERED  ([RowID]) ON [CRM_DATA]
GO
CREATE NONCLUSTERED INDEX [PI_ePassengerDetails06] ON [dbo].[ePassengerDetails] ([wBookingRid]) INCLUDE ([wPassengerBookingStatus], [wPersonRid], [wRouteRid]) ON [CRM_IDX]
GO
CREATE NONCLUSTERED INDEX [PI_ePassengerDetails_02] ON [dbo].[ePassengerDetails] ([wBookingRid], [wStatus]) ON [CRM_IDX]
GO
CREATE NONCLUSTERED INDEX [PI_ePassengerDetails_01] ON [dbo].[ePassengerDetails] ([wRoomBookingRid]) ON [CRM_IDX]
GO
CREATE NONCLUSTERED INDEX [PI_ePassengerDetails_03] ON [dbo].[ePassengerDetails] ([wStatus]) INCLUDE ([wBookingRid]) ON [CRM_IDX]
GO
CREATE NONCLUSTERED INDEX [PI_ePassengerDetails04] ON [dbo].[ePassengerDetails] ([wStatus], [wPassengerBookingStatus]) INCLUDE ([RowID], [wBookingRid], [wPersonRid]) ON [CRM_IDX]
GO
CREATE NONCLUSTERED INDEX [PI_ePassengerDetails05] ON [dbo].[ePassengerDetails] ([wStatus], [wPassengerBookingStatus]) INCLUDE ([wBookingRid], [wPersonRid]) ON [CRM_IDX]
GO

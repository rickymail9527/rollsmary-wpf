CREATE TABLE [dbo].[eBookingRoom]
(
[RowID] [bigint] NOT NULL,
[wHotelBookingRid] [bigint] NOT NULL,
[wRequestRid] [bigint] NOT NULL,
[wHotelRid] [bigint] NOT NULL,
[wHotelRoomRid] [bigint] NOT NULL,
[wCounterRid] [bigint] NOT NULL,
[wTravelAgencyRid] [bigint] NOT NULL,
[wOrderNo] [nvarchar] (60) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wBedType] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wStartDate] [date] NOT NULL,
[wEndtDate] [date] NOT NULL,
[wDayOfStay] [int] NOT NULL,
[wPaymentMethod] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wReceiptNo] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wVoucherNo] [varchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wConfirmationNo] [nvarchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCashReceiptNo] [nvarchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCashTransferReceiptNo] [varchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wGetKeyMethod] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCurrCode] [char] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wUseMemberCard] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eBookingHotel_wUseMemberCard] DEFAULT ('N'),
[wIncludeBreakfast] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eBookingHotel_wIncludeBreakfast] DEFAULT ('N'),
[wUseExtraAllotment] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eBookingHotel_wUseExtraAlloment] DEFAULT ('N'),
[wUseUpAllotment] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eBookingHotel_wUseUpAllotment] DEFAULT ('N'),
[wTotalAmount] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eBookingHotel_wTotalAmount] DEFAULT ((0)),
[wAdditionalFee] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eBookingHotel_wAdjustment] DEFAULT ((0)),
[wActualTotalAmount] [numeric] (18, 4) NOT NULL,
[wTotalCost] [numeric] (18, 4) NOT NULL,
[wRoomNo] [nvarchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eBookingHotel_wRoomNo] DEFAULT (''),
[wGetKeyPasscode] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eBookingHotel_wGetKeyPasscode] DEFAULT (''),
[wHasStaffGetKey] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eBookingHotel_wHasStaffGetKey] DEFAULT ('N'),
[wHasClientGetKey] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eBookingHotel_wHasClientGetKey] DEFAULT ('N'),
[wReGetKeyDate] [date] NULL,
[wSmsCount] [int] NOT NULL,
[wIsConsigned] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eBookingHotel_wIsConsigned] DEFAULT ('N'),
[wSameFloor] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eBookingHotel_wSameFloor] DEFAULT ('N'),
[wRoomExpenseState] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCallCustomer] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eBookingHotel_wCallCustomer] DEFAULT ('N'),
[wQuickCollectKey] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eBookingHotel_wQuickCollectKey] DEFAULT ('N'),
[wIsCleaning] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eBookingHotel_wIsCleaning] DEFAULT ('N'),
[wWarmReminderSMS] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eBookingHotel_wWarmReminderSMS] DEFAULT ('N'),
[wNoteRemark] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eBookingHotel_wNoteRemarks] DEFAULT ('N'),
[wIsConnectedRoom] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eBookingHotel_wIsConnectedRoom] DEFAULT ('N'),
[wRemark] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eBookingHotel_wRemark] DEFAULT (''),
[wCrtDt] [datetime2] NOT NULL,
[wCrtBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wAllotmentGroupRid] [bigint] NOT NULL,
[wRoomSMSSent] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eBookingR__wRoom__wRoomSMSSent] DEFAULT ('N'),
[wDisplayAgencyHotel] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eBookingR__wDisplayAgencyHotel] DEFAULT ('N'),
[wUseAgencyAllotment] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eBookingR__wUseAgencyAllotment] DEFAULT ('N'),
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eBookingR__wStatus] DEFAULT ('A'),
[wSeqNo] [int] NOT NULL CONSTRAINT [DF_eBookingRoom_wSeqNo] DEFAULT ((1)),
[wBookingStatus] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mLookUp_wBookingStatus] DEFAULT ('P'),
[wUnqualifiedRid] [bigint] NOT NULL CONSTRAINT [DF_eBookingRoom_wUnqualifiedRid] DEFAULT ((0)),
[wBookingRid] [bigint] NOT NULL CONSTRAINT [DF_eBookingRoom_wBookingRid] DEFAULT ((0)),
[wCheckoutRemarks] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wIsSmoke] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eBookingR__wIsSm__1552907D] DEFAULT ('N'),
[wIsExtraBed] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eBookingR__wIsEx__1646B4B6] DEFAULT ('N'),
[wVIPCompNo] [int] NOT NULL CONSTRAINT [DF__eBookingR__wVIPC__2A6DA8F4] DEFAULT ((0)),
[wVIPNo] [varchar] (64) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eBookingR__wVIPN__2B61CD2D] DEFAULT ('')
) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[eBookingRoom] ADD CONSTRAINT [PK_eBookingRoom] PRIMARY KEY CLUSTERED  ([RowID]) ON [CRM_DATA]
GO
CREATE NONCLUSTERED INDEX [PI_eBookingRoom_01] ON [dbo].[eBookingRoom] ([wHotelBookingRid], [wStatus]) ON [CRM_DATA]
GO
CREATE NONCLUSTERED INDEX [PI_eBookingRoom_03] ON [dbo].[eBookingRoom] ([wOrderNo], [wStatus], [wStartDate], [wEndtDate]) ON [CRM_DATA]
GO
CREATE NONCLUSTERED INDEX [PI_eBookingRoom_02] ON [dbo].[eBookingRoom] ([wRoomNo], [wStatus], [wStartDate], [wEndtDate]) ON [CRM_DATA]
GO
CREATE NONCLUSTERED INDEX [PI_eBookingRoom_05] ON [dbo].[eBookingRoom] ([wStatus], [wBookingRid]) INCLUDE ([RowID], [wBookingStatus], [wEndtDate], [wStartDate]) ON [CRM_DATA]
GO
CREATE NONCLUSTERED INDEX [PI_eBookingRoom_04] ON [dbo].[eBookingRoom] ([wStatus], [wEndtDate], [wBookingStatus]) INCLUDE ([RowID], [wBookingRid], [wStartDate]) ON [CRM_DATA]
GO
EXEC sp_addextendedproperty N'MS_Description', N'集團', 'SCHEMA', N'dbo', 'TABLE', N'eBookingRoom', 'COLUMN', N'wVIPCompNo'
GO
EXEC sp_addextendedproperty N'MS_Description', N'會員號碼', 'SCHEMA', N'dbo', 'TABLE', N'eBookingRoom', 'COLUMN', N'wVIPNo'
GO

CREATE TABLE [dbo].[eHotelChange]
(
[RowID] [bigint] NOT NULL,
[wRoomBookingRid] [bigint] NOT NULL,
[wAllotmentRid] [bigint] NOT NULL,
[wAction] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wOriStartDate] [date] NOT NULL,
[wOriEndDate] [date] NOT NULL,
[wNewStartDate] [date] NOT NULL,
[wNewEndDate] [date] NOT NULL,
[wDayOfStay] [int] NOT NULL,
[wVoucherNo] [varchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCashReceiptNo] [nvarchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCashTransferReceiptNo] [varchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wUseMemeberCard] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eHotelChange_wUseMemeberCard] DEFAULT ('N'),
[wUseExtraAllotment] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eHotelChange_wUseExtraAllotment] DEFAULT ('N'),
[wUseUpAllotment] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wGetKeyMethod] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wReGetKey] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eHotelChange_wReGetKey] DEFAULT ('N'),
[wChangeCheckinPwd] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eHotelChange_wChangeCheckinPwd] DEFAULT ('N'),
[wCurrCode] [char] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wPaymentMethod] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRemark] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eHotelChange_wRemark] DEFAULT (''),
[wCrtDt] [datetime2] NOT NULL,
[wCrtBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wOrderNo] [nvarchar] (60) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eHotelChange_wOrderNo] DEFAULT (''),
[wAmountChange] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eHotelChange_wAmountChange] DEFAULT ((0)),
[wBookingRid] [bigint] NOT NULL CONSTRAINT [DF_eHotelChange_wBookingRid] DEFAULT ((0)),
[wCostChange] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eHotelCha__wCost__2F132DD7] DEFAULT ((0)),
[wTotalAmount] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eHotelCha__wTota__6F8C0EF1] DEFAULT ((0)),
[wTotalCost] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eHotelCha__wTota__7080332A] DEFAULT ((0)),
[wDateChange] [nvarchar] (64) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[eHotelChange] ADD CONSTRAINT [PK_eHotelChange] PRIMARY KEY CLUSTERED  ([RowID]) ON [CRM_DATA]
GO
CREATE NONCLUSTERED INDEX [PI_eHotelChange_01] ON [dbo].[eHotelChange] ([wRoomBookingRid], [wAction]) ON [CRM_DATA]
GO

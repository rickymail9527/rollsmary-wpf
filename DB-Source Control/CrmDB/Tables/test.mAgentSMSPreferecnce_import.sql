CREATE TABLE [test].[mAgentSMSPreferecnce_import]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wAgentCodeIn] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wName] [nvarchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[ito_SMSStop] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[ito_SMSStopBooking] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[ito_SMSStopBookingAirTicket] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[ito_SMSStopBookingBoarding] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[ito_SMSStopBookingCar] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[ito_SMSStopBookingEvent] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[ito_SMSStopBookingExpenses] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[ito_SMSStopBookingFerry] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[ito_SMSStopBookingHelicopter] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[ito_SMSStopBookingHotel] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[ito_SMSStopBookingRestaurant] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[ito_SMSStopRoomKey] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[ito_StopAllExpense] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[ito_smsstopbookingprivateplane] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[ito_StopSMSBookingRoomExpenses] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[ito_smsstopwarmreminder] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [CRM_DATA]
GO
ALTER TABLE [test].[mAgentSMSPreferecnce_import] ADD CONSTRAINT [PK_mAgentSMSPreferecnce_import] PRIMARY KEY CLUSTERED  ([RowID]) ON [CRM_DATA]
GO

CREATE TABLE [dbo].[eAllotmentTicket]
(
[RowID] [bigint] NOT NULL,
[wTicketNo] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCounterRid] [bigint] NOT NULL,
[wExpiryDate] [date] NULL,
[wTicketType] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAllotmentTicket_wTicketType] DEFAULT ('FERRY'),
[wRouteRid] [bigint] NULL,
[wClassCd] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAmount] [numeric] (18, 4) NOT NULL,
[wRemark] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAllotmentTicket_wRemark] DEFAULT (''),
[wAllotmentStatus] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAllotmentTicket_wStatus] DEFAULT ('A'),
[wBookingRid] [bigint] NULL,
[wCrtDt] [datetime2] NOT NULL,
[wCrtBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wSvCtrCode] [nvarchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCurrCode] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wInitialsTkt] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wTicketNum] [int] NOT NULL
) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[eAllotmentTicket] ADD CONSTRAINT [PK_eAllotmentTicket] PRIMARY KEY CLUSTERED  ([RowID]) ON [CRM_DATA]
GO

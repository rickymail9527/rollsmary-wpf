CREATE TABLE [dbo].[eTravelAgencyInvoice]
(
[RowID] [bigint] NOT NULL,
[wHotelBookingRid] [bigint] NOT NULL,
[wInvoiceNo] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wTravelAgencyRid] [bigint] NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCrtBy] [bigint] NOT NULL,
[wCrtDt] [datetime] NOT NULL,
[wUpdDt] [datetime] NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wHotelRid] [bigint] NOT NULL,
[wStartDate] [datetime2] NOT NULL,
[wEndDate] [datetime2] NOT NULL,
[wDayOfStay] [int] NOT NULL,
[wNumberOfRoom] [int] NOT NULL,
[wRemark] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wBedType] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wPersonName] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS MASKED WITH (FUNCTION = 'partial(1, "X", 0)') NOT NULL,
[wAgentCode] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL
)
GO
ALTER TABLE [dbo].[eTravelAgencyInvoice] ADD CONSTRAINT [PK_eTravelAgencyInvoice] PRIMARY KEY CLUSTERED ([RowID])
GO
CREATE NONCLUSTERED INDEX [PI_eTravelAgencyInvoice_01] ON [dbo].[eTravelAgencyInvoice] ([wHotelBookingRid])
GO

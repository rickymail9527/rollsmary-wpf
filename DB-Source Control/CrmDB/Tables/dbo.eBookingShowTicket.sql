CREATE TABLE [dbo].[eBookingShowTicket]
(
[RowId] [bigint] NOT NULL,
[wBookingShowRid] [bigint] NOT NULL,
[wShowTicketPriceRid] [bigint] NOT NULL,
[wQuantity] [int] NOT NULL,
[wAmount] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eBookingShowTicket_wAmount_1] DEFAULT ((0)),
[wCost] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eBookingShowTicket_wCost_1] DEFAULT ((0))
) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[eBookingShowTicket] ADD CONSTRAINT [PK_eBookingShowTicket] PRIMARY KEY CLUSTERED  ([RowId]) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[eBookingShowTicket] ADD CONSTRAINT [FK_eBookingShowTicketDtl_mShowTicketPrice] FOREIGN KEY ([wShowTicketPriceRid]) REFERENCES [dbo].[mShowTicketPrice] ([RowID])
GO

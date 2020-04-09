CREATE TABLE [dbo].[mRouteTicket]
(
[RowID] [bigint] NOT NULL,
[wRouteRid] [bigint] NOT NULL,
[wTicketType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mRouteTicketType_wStatus] DEFAULT ('A'),
[wSeqNo] [int] NOT NULL CONSTRAINT [DF_mRouteTicketType_wSeqNo] DEFAULT ((1)),
[wCrtDt] [datetime2] NOT NULL,
[wCrtBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL
) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[mRouteTicket] ADD CONSTRAINT [PK_mRouteTicket] PRIMARY KEY CLUSTERED  ([RowID]) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[mRouteTicket] WITH NOCHECK ADD CONSTRAINT [FK_mRouteTicket_mRoute] FOREIGN KEY ([wRouteRid]) REFERENCES [dbo].[mRoute] ([RowID])
GO

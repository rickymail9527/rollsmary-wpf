CREATE TABLE [dbo].[eTicketCollection]
(
[RowID] [bigint] NOT NULL,
[wBookingRid] [bigint] NOT NULL,
[wTicCollPoint] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wIsCollected] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCollDate] [datetime2] NULL,
[wCollStaff] [nvarchar] (64) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCollRemark] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wSeqNo] [int] NULL,
[wCrtBy] [bigint] NOT NULL,
[wCrtDt] [datetime] NOT NULL,
[wUpdDt] [datetime] NOT NULL,
[wUpdBy] [bigint] NOT NULL
) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[eTicketCollection] ADD CONSTRAINT [PK_eTicketsCollection] PRIMARY KEY CLUSTERED  ([RowID]) ON [CRM_DATA]
GO
CREATE NONCLUSTERED INDEX [PI_eTicketCollection_01] ON [dbo].[eTicketCollection] ([wBookingRid]) ON [CRM_DATA]
GO

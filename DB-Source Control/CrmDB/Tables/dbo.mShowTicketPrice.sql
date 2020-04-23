CREATE TABLE [dbo].[mShowTicketPrice]
(
[RowID] [bigint] NOT NULL,
[wShowRid] [bigint] NOT NULL,
[wTicketType] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAmount] [numeric] (18, 2) NOT NULL,
[wCost] [numeric] (18, 2) NOT NULL,
[wCurrCode] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wSeqNo] [int] NOT NULL,
[wCrtDt] [datetime2] NOT NULL,
[wCrtBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL
) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[mShowTicketPrice] ADD CONSTRAINT [PK__mShowTic__FFEE745138ACFA11] PRIMARY KEY CLUSTERED  ([RowID]) ON [CRM_DATA]
GO

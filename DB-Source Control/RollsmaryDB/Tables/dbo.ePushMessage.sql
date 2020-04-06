CREATE TABLE [dbo].[ePushMessage]
(
[RowID] [bigint] NOT NULL,
[wMessageType] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wMessage] [nvarchar] (2000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wMessageParam] [varchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wUpdDt] [datetime2] NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[ePushMessage] ADD CONSTRAINT [PK_ePushMessage] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

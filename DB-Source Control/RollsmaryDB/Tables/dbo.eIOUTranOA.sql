CREATE TABLE [dbo].[eIOUTranOA]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL,
[wCurDateTime] [datetime2] NOT NULL,
[wIOURID] [bigint] NOT NULL,
[wIOURefNo] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wOARefNo] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eIOUTranOA] ADD CONSTRAINT [PK_eIOUTranOA] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

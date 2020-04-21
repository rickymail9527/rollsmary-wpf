CREATE TABLE [dbo].[eTelebet3rdCompMap]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[w3rdComparyCode] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCompCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eTelebet3rdCompMap] ADD CONSTRAINT [PK_eTelebet3rdCompMap] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

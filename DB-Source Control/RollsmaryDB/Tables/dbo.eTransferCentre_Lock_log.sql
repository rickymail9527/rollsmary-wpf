CREATE TABLE [dbo].[eTransferCentre_Lock_log]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wGuid] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wBlockByGuid] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wStartDt] [datetime2] NOT NULL,
[wEndDt] [datetime2] NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eTransferCentre_Lock_log] ADD CONSTRAINT [PK_eTransferCentre_Lock_log] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

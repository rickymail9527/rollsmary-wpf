CREATE TABLE [dbo].[eIOUDialDtl]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wRefRID] [bigint] NOT NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wKey] [varchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wStatus] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eIOUDialDtl] ADD CONSTRAINT [PK_eIOUDialDtl] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

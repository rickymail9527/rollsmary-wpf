CREATE TABLE [dbo].[eSettleInstant_Lock]
(
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wGuid] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wLstUpdDt] [datetime2] NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eSettleInstant_Lock] ADD CONSTRAINT [PK_eSettleInstant_Lock] PRIMARY KEY CLUSTERED  ([wAgentCodeIn]) ON [OLTP_DFG]
GO

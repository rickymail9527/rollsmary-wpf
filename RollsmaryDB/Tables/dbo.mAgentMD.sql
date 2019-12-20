CREATE TABLE [dbo].[mAgentMD]
(
[RowID] [bigint] NOT NULL,
[wAgentCodeIn] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCurDateTime] [datetime2] NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mAgentMD_wType] DEFAULT ('INCLUDE_LINE')
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mAgentMD] ADD CONSTRAINT [PK_mAgentMD] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [PI-mAgentMD01] ON [dbo].[mAgentMD] ([wAgentCodeIn]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [PI-mAgentMD02] ON [dbo].[mAgentMD] ([wAgentCodeIn], [wStatus]) ON [OLTP_DFG]
GO

CREATE TABLE [dbo].[eVIPInTouchAgentIdentity]
(
[RowID] [bigint] NOT NULL,
[wTableRid] [bigint] NOT NULL,
[wTableName] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAuthIdentity] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eVIPInTouchAgentIdentity] ADD CONSTRAINT [PK_eVIPInTouchAgentIdentity] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [PI_eVIPInTouchAgentIdentity_01] ON [dbo].[eVIPInTouchAgentIdentity] ([wTableRid], [wTableName]) INCLUDE ([wAuthIdentity]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO

CREATE TABLE [dbo].[eVIPServiceStaff]
(
[RowID] [bigint] NOT NULL,
[wTableRid] [bigint] NOT NULL,
[wTableName] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wUsrRID] [bigint] NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eVIPServiceStaff] ADD CONSTRAINT [PK_wVIPServiceStaff] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [PI_eVIPServiceStaff_01] ON [dbo].[eVIPServiceStaff] ([wTableRid], [wTableName]) INCLUDE ([wUsrRID]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO

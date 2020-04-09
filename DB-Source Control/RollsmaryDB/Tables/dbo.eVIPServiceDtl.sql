CREATE TABLE [dbo].[eVIPServiceDtl]
(
[RowID] [bigint] NOT NULL,
[wVIPServiceRid] [bigint] NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRemark] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wAuditLog] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eVIPServiceDtl_wAuditLog] DEFAULT ('')
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eVIPServiceDtl] ADD CONSTRAINT [PK_eVIPServiceDtl] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [PI_eVIPServiceDtl_01] ON [dbo].[eVIPServiceDtl] ([wVIPServiceRid], [wUpdDt] DESC) INCLUDE ([RowID], [wRemark], [wStatus], [wUpdBy]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO

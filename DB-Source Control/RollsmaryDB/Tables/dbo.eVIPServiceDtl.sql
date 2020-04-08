CREATE TABLE [dbo].[eVIPServiceDtl]
(
[RowID] [bigint] NOT NULL,
[wVIPServiceRid] [bigint] NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRemark] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAuditLog] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eVIPServiceDtl_wAuditLog] DEFAULT (''),
[wUpdDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eVIPServiceDtl] ADD CONSTRAINT [PK_eVIPServiceDtl] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [PI_eVIPServiceDtl_01] ON [dbo].[eVIPServiceDtl] ([wVIPServiceRid], [wUpdDt] DESC) INCLUDE ([RowID], [wRemark], [wStatus], [wUpdBy]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
EXEC sp_addextendedproperty N'MS_Description', N'新增服務項目記錄, 更新狀態, 修改服務內容', 'SCHEMA', N'dbo', 'TABLE', N'eVIPServiceDtl', 'COLUMN', N'wAuditLog'
GO
EXEC sp_addextendedproperty N'MS_Description', N'P = PROCESS處理中, C = COMPLETE已完成, D = CANCEL已取消', 'SCHEMA', N'dbo', 'TABLE', N'eVIPServiceDtl', 'COLUMN', N'wStatus'
GO

CREATE TABLE [dbo].[eApiAuthTranDtl]
(
[RowID] [bigint] NOT NULL,
[wRefRowID] [bigint] NOT NULL,
[wProcessID] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wStartDateTime] [datetime2] NOT NULL,
[wQueryStr] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eApiAuthTranDtl_wQueryStr] DEFAULT ('')
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[eApiAuthTranDtl] ADD CONSTRAINT [PK_[eApiAuthTranDtl] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [idx_RefRowID] ON [dbo].[eApiAuthTranDtl] ([wRefRowID]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [idx_RefRowID_ProcessID] ON [dbo].[eApiAuthTranDtl] ([wRefRowID], [wProcessID]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [PI_eApiAuthTranDtl02] ON [dbo].[eApiAuthTranDtl] ([wRefRowID], [wProcessID]) INCLUDE ([wStartDateTime]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [PI_eApiAuthTranDtl01] ON [dbo].[eApiAuthTranDtl] ([wStartDateTime], [wProcessID]) INCLUDE ([wRefRowID]) ON [PRIMARY]
GO

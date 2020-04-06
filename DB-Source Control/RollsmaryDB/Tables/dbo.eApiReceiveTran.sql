CREATE TABLE [dbo].[eApiReceiveTran]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wCurDateTime] [datetime2] NOT NULL,
[wApiName] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCheckKey] [varchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wGuid] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[eApiReceiveTran] ADD CONSTRAINT [PK_eApiReceiveTran] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO
CREATE UNIQUE NONCLUSTERED INDEX [PI_eApiReceiveTran01] ON [dbo].[eApiReceiveTran] ([wApiName], [wCheckKey]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
EXEC sp_addextendedproperty N'MS_Description', N'key in api', 'SCHEMA', N'dbo', 'TABLE', N'eApiReceiveTran', 'COLUMN', N'wCheckKey'
GO

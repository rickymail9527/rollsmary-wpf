CREATE TABLE [dbo].[SysTable]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[ItemCode] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[ItemDesc] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[ItemValue] [nvarchar] (4000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[ItemType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[CompNo] [int] NOT NULL,
[IsEditByUser] [smallint] NOT NULL,
[LocationGrp] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[SysTable] ADD CONSTRAINT [PK_SysTable] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

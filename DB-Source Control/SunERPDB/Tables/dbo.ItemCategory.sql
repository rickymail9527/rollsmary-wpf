CREATE TABLE [dbo].[ItemCategory]
(
[RowID] [bigint] NOT NULL,
[CategoryRID] [bigint] NOT NULL,
[CompNo] [int] NOT NULL,
[CategoryCName] [nvarchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_ItemCategory_CategoryCName] DEFAULT (''),
[CategoryEName] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[FreeItem] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_ItemCategory_FreeItem] DEFAULT ('N'),
[CategoryLevel] [bigint] NOT NULL,
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_ItemCategory_RecStatus] DEFAULT ('A'),
[UpdBy] [bigint] NOT NULL,
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF_ItemCategory_UpdDT] DEFAULT ([dbo].[fnUTC8Now]())
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[ItemCategory] ADD CONSTRAINT [PK_ItemCategory] PRIMARY KEY CLUSTERED  ([RowID], [CategoryRID], [CompNo]) ON [OLTP_DFG]
GO
EXEC sp_addextendedproperty N'MS_Description', N'N / Y', 'SCHEMA', N'dbo', 'TABLE', N'ItemCategory', 'COLUMN', N'FreeItem'
GO
EXEC sp_addextendedproperty N'MS_Description', N'A / T', 'SCHEMA', N'dbo', 'TABLE', N'ItemCategory', 'COLUMN', N'RecStatus'
GO

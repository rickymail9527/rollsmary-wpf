CREATE TABLE [dbo].[ItemChoiceDtl]
(
[RowID] [bigint] NOT NULL,
[Remark] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_ItemChoiceDtl_RecStatus] DEFAULT ('A'),
[UpdBy] [bigint] NOT NULL,
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF_ItemChoiceDtl_UpdDT] DEFAULT ([dbo].[fnUTC8Now]())
) ON [OLTP_DFG]
GO
EXEC sp_addextendedproperty N'MS_Description', N'A / T', 'SCHEMA', N'dbo', 'TABLE', N'ItemChoiceDtl', 'COLUMN', N'RecStatus'
GO

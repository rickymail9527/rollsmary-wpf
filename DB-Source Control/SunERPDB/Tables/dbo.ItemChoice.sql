CREATE TABLE [dbo].[ItemChoice]
(
[RowID] [bigint] NOT NULL,
[Remark] [nvarchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_ItemChoice_RecStatus] DEFAULT ('A'),
[UpdBy] [bigint] NOT NULL,
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF_ItemChoice_UpdDT] DEFAULT ([dbo].[fnUTC8Now]())
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[ItemChoice] ADD CONSTRAINT [PK_ItemChoice] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

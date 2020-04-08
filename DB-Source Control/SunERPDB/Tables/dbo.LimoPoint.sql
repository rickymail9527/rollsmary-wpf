CREATE TABLE [dbo].[LimoPoint]
(
[RowID] [bigint] NOT NULL,
[PointCName] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[PointEName] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF_LimoPoint_UpdDT] DEFAULT ([dbo].[fnUTC8Now]())
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[LimoPoint] ADD CONSTRAINT [PK_LimoPoint] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

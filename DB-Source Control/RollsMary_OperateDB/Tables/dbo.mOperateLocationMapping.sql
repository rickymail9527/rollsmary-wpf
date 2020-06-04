CREATE TABLE [dbo].[mOperateLocationMapping]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wLocationGrpRid] [bigint] NOT NULL,
[wPlaceCode] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mOperateLocationMapping] ADD CONSTRAINT [mOperateLocationMapping_pk] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mOperateLocationMapping] ADD CONSTRAINT [UQ_mOperateLocationMapping_wPlaceCode] UNIQUE NONCLUSTERED  ([wPlaceCode]) ON [OLTP_IFG]
GO

CREATE TABLE [dbo].[RelationDtl]
(
[RowID] [bigint] NOT NULL,
[RelationRid] [bigint] NOT NULL CONSTRAINT [DF_RelationDtl_RelationRid] DEFAULT (''),
[RefTable] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_RelationDtl_RefTable] DEFAULT (''),
[RefRid] [bigint] NOT NULL CONSTRAINT [DF_RelationDtl_RefRid] DEFAULT ((0)),
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_RelationDtl_RecStatus] DEFAULT ('A'),
[UpdBy] [bigint] NOT NULL CONSTRAINT [DF_RelationDtl_UpdBy] DEFAULT ((0)),
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF_RelationDtl_UpdDT] DEFAULT ([dbo].[fnUTC8Now]()),
[CrtBy] [bigint] NOT NULL CONSTRAINT [DF_RelationDtl_CrtBy] DEFAULT ((0)),
[CrtTimestamp] [datetime2] NOT NULL CONSTRAINT [DF_RelationDtl_CrtTimestamp] DEFAULT ([dbo].[fnUTC8Now]())
)
GO
ALTER TABLE [dbo].[RelationDtl] ADD CONSTRAINT [PK_RelationDtl] PRIMARY KEY CLUSTERED  ([RowID])
GO

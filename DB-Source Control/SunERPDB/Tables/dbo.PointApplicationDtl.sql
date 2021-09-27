CREATE TABLE [dbo].[PointApplicationDtl]
(
[RowID] [bigint] NOT NULL,
[RefRID] [bigint] NOT NULL,
[MainType] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[SubType] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[Period] [char] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[CrtTimestamp] [datetime2] NOT NULL,
[CreatedBy] [bigint] NOT NULL,
[UpdDt] [datetime2] NOT NULL,
[UpdBy] [bigint] NOT NULL
)
GO
ALTER TABLE [dbo].[PointApplicationDtl] ADD CONSTRAINT [PK__PointApp__FFEE7451546C4DC2] PRIMARY KEY CLUSTERED  ([RowID])
GO

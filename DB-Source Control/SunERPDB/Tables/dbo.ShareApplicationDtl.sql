CREATE TABLE [dbo].[ShareApplicationDtl]
(
[RowID] [bigint] NOT NULL,
[RefRID] [bigint] NOT NULL,
[MainType] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[Quantity] [int] NOT NULL,
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[CrtTimestamp] [datetime2] NOT NULL,
[CreatedBy] [bigint] NOT NULL,
[UpdDt] [datetime2] NOT NULL,
[UpdBy] [bigint] NOT NULL
)
GO
ALTER TABLE [dbo].[ShareApplicationDtl] ADD CONSTRAINT [PK__ShareApp__FFEE745117FC9E5F] PRIMARY KEY CLUSTERED  ([RowID])
GO

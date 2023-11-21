CREATE TABLE [dbo].[MthEndCommissionApplicationDtl]
(
[RowID] [bigint] NOT NULL,
[RefRID] [bigint] NOT NULL,
[MainType] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[CrtTimestamp] [datetime2] NOT NULL CONSTRAINT [DF_MthEndCommissionApplicationDtl_CrtTimestamp] DEFAULT ([dbo].[fnUTC8Now]()),
[CreatedBy] [bigint] NOT NULL,
[UpdDt] [datetime2] NOT NULL,
[UpdBy] [bigint] NOT NULL
)
GO
ALTER TABLE [dbo].[MthEndCommissionApplicationDtl] ADD CONSTRAINT [PK_MthEndCommissionApplicationDtl] PRIMARY KEY CLUSTERED ([RowID])
GO

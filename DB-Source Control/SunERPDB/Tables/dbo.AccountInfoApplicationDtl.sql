CREATE TABLE [dbo].[AccountInfoApplicationDtl]
(
[RowID] [bigint] NOT NULL,
[RefRID] [bigint] NOT NULL,
[MainType] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[SubType] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[CrtTimestamp] [datetime2] NOT NULL,
[CreatedBy] [bigint] NOT NULL,
[UpdDt] [datetime2] NOT NULL,
[UpdBy] [bigint] NOT NULL
)
GO
ALTER TABLE [dbo].[AccountInfoApplicationDtl] ADD CONSTRAINT [PK_AccountInfoApplicationDtl] PRIMARY KEY CLUSTERED ([RowID])
GO

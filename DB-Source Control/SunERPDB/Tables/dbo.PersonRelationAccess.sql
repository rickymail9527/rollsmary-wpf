CREATE TABLE [dbo].[PersonRelationAccess]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[PersonRelationRID] [bigint] NOT NULL,
[AuTypeCode] [nvarchar] (25) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[RecValue] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[UpdBy] [bigint] NOT NULL,
[UpdDT] [datetime2] NOT NULL,
[Remark] [varchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL DEFAULT ('')
)
GO

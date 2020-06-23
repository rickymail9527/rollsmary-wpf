CREATE TABLE [dbo].[PersonProfileExt]
(
[RowID] [bigint] NOT NULL,
[PersonProfileRID] [bigint] NOT NULL CONSTRAINT [DF_PersonProfileExt_PersonProfileRID] DEFAULT ((0)),
[ExtType] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PersonProfileExt_ExtType] DEFAULT (''),
[ItemCode] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[ExtValue] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PersonProfileExt_ExtValue] DEFAULT (''),
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PersonProfileExt_RecStatus] DEFAULT ('A'),
[UpdBy] [bigint] NOT NULL CONSTRAINT [DF_PersonProfileExt_UpdBy] DEFAULT ((0)),
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF_PersonProfileExt_UpdDT] DEFAULT ([dbo].[fnUTC8Now]()),
[CrtBy] [bigint] NOT NULL CONSTRAINT [DF_PersonProfileExt_CrtBy] DEFAULT ((0)),
[CrtTimestamp] [datetime2] NOT NULL CONSTRAINT [DF_PersonProfileExt_CrtTimestamp] DEFAULT ([dbo].[fnUTC8Now]())
)
GO
ALTER TABLE [dbo].[PersonProfileExt] ADD CONSTRAINT [PK_PersonProfileExt] PRIMARY KEY CLUSTERED  ([RowID])
GO

CREATE TABLE [dbo].[Relation]
(
[RowID] [bigint] NOT NULL,
[PreferenceRefTable] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_Relation_PreferenceRefTable] DEFAULT (''),
[PreferenceRefRid] [bigint] NOT NULL CONSTRAINT [DF_Relation_PreferenceRefRid] DEFAULT ((0)),
[Relation] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_Relation_Relation] DEFAULT (''),
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_Relation_RecStatus] DEFAULT ('A'),
[UpdBy] [bigint] NOT NULL CONSTRAINT [DF_Relation_UpdBy] DEFAULT ((0)),
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF_Relation_UpdDT] DEFAULT ([dbo].[fnUTC8Now]()),
[CrtBy] [bigint] NOT NULL CONSTRAINT [DF_Relation_CrtBy] DEFAULT ((0)),
[CrtTimestamp] [datetime2] NOT NULL CONSTRAINT [DF_Relation_CrtTimestamp] DEFAULT ([dbo].[fnUTC8Now]()),
[PersonProfileRID] [bigint] NOT NULL CONSTRAINT [D_Relation_PersonProfileRID] DEFAULT ((0))
)
GO
ALTER TABLE [dbo].[Relation] ADD CONSTRAINT [PK_Relation] PRIMARY KEY CLUSTERED  ([RowID])
GO

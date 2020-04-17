CREATE TABLE [dbo].[eMDContactNotesDtl]
(
[RowID] [bigint] NOT NULL,
[wMDContactNotesRid] [bigint] NOT NULL,
[wCategory] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wOption] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wValue] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eMDContactNotesDtl] ADD CONSTRAINT [PK_eMDContactNotesDtl] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

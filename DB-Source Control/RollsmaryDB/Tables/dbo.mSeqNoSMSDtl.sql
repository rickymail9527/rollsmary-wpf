CREATE TABLE [dbo].[mSeqNoSMSDtl]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wRoomId] [int] NOT NULL DEFAULT ((0)),
[wTel] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS MASKED WITH (FUNCTION = 'partial(1, "X", 0)') NULL CONSTRAINT [DF__mSeqNoSMSD__wTel__6E814571] DEFAULT (''),
[wYear] [varchar] (4) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wMonth] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wSeqNo] [int] NOT NULL DEFAULT ((1))
)
GO
ALTER TABLE [dbo].[mSeqNoSMSDtl] ADD PRIMARY KEY CLUSTERED ([RowID])
GO
CREATE NONCLUSTERED INDEX [missing_index_89_88_mSeqNoSMSDtl] ON [dbo].[mSeqNoSMSDtl] ([wRoomId], [wTel], [wYear], [wMonth])
GO

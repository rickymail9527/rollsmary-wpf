CREATE TABLE [dbo].[SeqNo]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[CompNo] [int] NOT NULL CONSTRAINT [DF_SeqNo_CompNo] DEFAULT ((0)),
[CageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_SeqNo_CageCodeIn] DEFAULT (''),
[TableCode] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_SeqNo_TableCode] DEFAULT (''),
[SeqNo] [bigint] NOT NULL CONSTRAINT [DF_SeqNo_SeqNo] DEFAULT ((0)),
[Prefix] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_SeqNo_Prefix] DEFAULT (''),
[SeqYear] [varchar] (4) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_SeqNo_SeqYear] DEFAULT ('')
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[SeqNo] ADD CONSTRAINT [PK_SeqNo] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [SeqNo_idx01] ON [dbo].[SeqNo] ([CompNo], [CageCodeIn], [TableCode]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO

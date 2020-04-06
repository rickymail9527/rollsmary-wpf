CREATE TABLE [dbo].[mSeqNoRollTran]
(
[RowID] [int] NOT NULL IDENTITY(1, 1),
[wCompNo] [int] NOT NULL,
[wTableCode] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wSeqNo] [bigint] NOT NULL
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[mSeqNoRollTran] ADD CONSTRAINT [PK__mSeqNoRollTran] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO
ALTER TABLE [dbo].[mSeqNoRollTran] ADD CONSTRAINT [UC_mSeqNoRollTran_wCompNo_wTableCode] UNIQUE NONCLUSTERED  ([wCompNo], [wTableCode]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO

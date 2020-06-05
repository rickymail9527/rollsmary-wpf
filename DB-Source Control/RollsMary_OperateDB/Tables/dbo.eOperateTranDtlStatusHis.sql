CREATE TABLE [dbo].[eOperateTranDtlStatusHis]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wOperateTranRID] [bigint] NOT NULL,
[wOperateTranDtlRID] [bigint] NOT NULL,
[wSeqNo] [int] NOT NULL,
[wCurDateTime] [datetime2] NOT NULL,
[wStatusPlace] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wStatusOperate] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eOperateTranDtlStatusHis] ADD CONSTRAINT [PK_eOperateTranDtlStatusHis] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

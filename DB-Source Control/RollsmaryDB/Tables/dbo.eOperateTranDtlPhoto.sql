CREATE TABLE [dbo].[eOperateTranDtlPhoto]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wOperateTranDtlRID] [bigint] NOT NULL,
[wSeqNo] [int] NOT NULL,
[wPhoto] [varbinary] (max) NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eOperateT__wStat__6AC759D4] DEFAULT ('O'),
[wUpdBy] [bigint] NOT NULL CONSTRAINT [DF__eOperateT__wUpdB__6BBB7E0D] DEFAULT ((0)),
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__eOperateT__wUpdD__6CAFA246] DEFAULT ([dbo].[fnUTC8Now]()),
[wImportRID] [bigint] NULL,
[wGameSet] [int] NULL CONSTRAINT [DF__eOperateT__wGame__6DA3C67F] DEFAULT ((1)),
[wTableName] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eOperateT__wTabl__6E97EAB8] DEFAULT ('')
) ON [OLTP_DFG]
WITH
(
DATA_COMPRESSION = PAGE
)
GO
ALTER TABLE [dbo].[eOperateTranDtlPhoto] ADD CONSTRAINT [eOperateTranDtlPhoto_pk] PRIMARY KEY CLUSTERED  ([RowID]) WITH (DATA_COMPRESSION = PAGE) ON [OLTP_DFG]
GO

CREATE TABLE [dbo].[eOperateTableHis]
(
[RowID] [bigint] NOT NULL IDENTITY(10000001, 1),
[wOperateTranRID] [bigint] NOT NULL,
[wCurDateTime] [datetime2] NOT NULL,
[wTableName] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wTableLimit] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wTableAmt] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wWinLoss] [decimal] (18, 4) NOT NULL,
[wRolling] [decimal] (18, 4) NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eOperateTableHis] ADD CONSTRAINT [PK_eOperateTableHis] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

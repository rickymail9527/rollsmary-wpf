CREATE TABLE [dbo].[eOperateTranCustHis]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wOperateTranRID] [bigint] NOT NULL,
[wOperateTranDate] [datetime2] NOT NULL,
[wCapitalHKD] [numeric] (18, 4) NULL,
[wRollingHKD] [numeric] (18, 4) NULL,
[wWinLossHKD] [numeric] (18, 4) NULL,
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wAddCapital] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eOperateTranCustHis] ADD CONSTRAINT [PK_eOperateTranCustHis] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

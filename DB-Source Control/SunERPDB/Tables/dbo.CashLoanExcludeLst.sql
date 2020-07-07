CREATE TABLE [dbo].[CashLoanExcludeLst]
(
[RowID] [bigint] NOT NULL,
[RefNo] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[CrtTimestamp] [datetime2] NOT NULL CONSTRAINT [DF_CashLoanExcludeLst_CrtTimestamp] DEFAULT ([dbo].[fnUTC8Now]()),
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CashLoanExcludeLst_RecStatus] DEFAULT ('A'),
[UpdBy] [bigint] NOT NULL CONSTRAINT [DF_CashLoanExcludeLst_UpdBy] DEFAULT ((1000000000)),
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF_CashLoanExcludeLst_UpdDT] DEFAULT ([dbo].[fnUTC8Now]())
)
GO
ALTER TABLE [dbo].[CashLoanExcludeLst] ADD CONSTRAINT [PK_CashLoanExcludeLst] PRIMARY KEY CLUSTERED  ([RowID])
GO

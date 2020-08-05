CREATE TABLE [dbo].[CashLoanControl]
(
[RowID] [bigint] NOT NULL,
[RefNo] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[CrtTimestamp] [datetime2] NOT NULL CONSTRAINT [DF_CashLoanControl_CrtTimestamp] DEFAULT ([dbo].[fnUTC8Now]()),
[RecDate] [date] NOT NULL,
[DueDate] [date] NOT NULL,
[SignStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CashLoanControl_SignStatus] DEFAULT ('N'),
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CashLoanControl_RecStatus] DEFAULT ('A'),
[UpdBy] [bigint] NOT NULL CONSTRAINT [DF_CashLoanControl_UpdBy] DEFAULT ((1000000000)),
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF_CashLoanControl_UpdDT] DEFAULT ([dbo].[fnUTC8Now]())
)
GO
ALTER TABLE [dbo].[CashLoanControl] ADD CONSTRAINT [PK_CashLoanControl] PRIMARY KEY CLUSTERED  ([RowID])
GO

CREATE TABLE [dbo].[CashLoanAssess]
(
[RowID] [bigint] NOT NULL,
[RefNo] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[CrtTimestamp] [datetime2] NOT NULL CONSTRAINT [DF_CashLoanAssess_CrtTimestamp] DEFAULT ([dbo].[fnUTC8Now]()),
[AssessDate] [date] NOT NULL,
[Assessors] [nvarchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[AssessLocation] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[AssessRemark] [nvarchar] (2000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CashLoanAssess_RecStatus] DEFAULT ('A'),
[UpdBy] [bigint] NOT NULL CONSTRAINT [DF_CashLoanAssess_UpdBy] DEFAULT ((1000000000)),
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF_CashLoanAssess_UpdDT] DEFAULT ([dbo].[fnUTC8Now]())
)
GO
ALTER TABLE [dbo].[CashLoanAssess] ADD CONSTRAINT [PK_CashLoanAssess] PRIMARY KEY CLUSTERED  ([RowID])
GO

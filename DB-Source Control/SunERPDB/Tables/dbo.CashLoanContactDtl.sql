CREATE TABLE [dbo].[CashLoanContactDtl]
(
[RowID] [bigint] NOT NULL,
[ContactRID] [bigint] NOT NULL,
[RecType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[RecDate] [date] NOT NULL,
[RecStartDate] [date] NOT NULL,
[RecRemark] [nvarchar] (2000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[UpdBy] [bigint] NOT NULL CONSTRAINT [DF_CashLoanContactDtl_UpdBy] DEFAULT ((1000000000)),
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF_CashLoanContactDtl_UpdDT] DEFAULT ([dbo].[fnUTC8Now]())
)
GO
ALTER TABLE [dbo].[CashLoanContactDtl] ADD CONSTRAINT [PK_CashLoanContactDtl] PRIMARY KEY CLUSTERED  ([RowID])
GO

CREATE TABLE [dbo].[CashLoanLitigateDtl]
(
[RowID] [bigint] NOT NULL CONSTRAINT [DF_CashLoanLitigateDtl_RowID] DEFAULT ((0)),
[LitigateRID] [bigint] NOT NULL CONSTRAINT [DF_CashLoanLitigateDtl_CreditLitigateRID] DEFAULT ((0)),
[CrtTimestamp] [datetime2] NOT NULL CONSTRAINT [DF_CashLoanLitigateDtl_CrtTimestamp] DEFAULT ([dbo].[fnUTC8Now]()),
[RecDate] [date] NOT NULL CONSTRAINT [DF_CashLoanLitigateDtl_RecDate] DEFAULT ([dbo].[fnUTC8Now]()),
[RecRemark] [nvarchar] (2000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CashLoanLitigateDtl_RecRemark] DEFAULT (''),
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CashLoanLitigateDtl_RecStatus] DEFAULT ('A'),
[UpdBy] [bigint] NOT NULL CONSTRAINT [DF_CashLoanLitigateDtl_UpdBy] DEFAULT ((1000000000)),
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF_CashLoanLitigateDtl_UpdDT] DEFAULT ([dbo].[fnUTC8Now]())
)
GO
ALTER TABLE [dbo].[CashLoanLitigateDtl] ADD CONSTRAINT [PK_CashLoanLitigateDtl] PRIMARY KEY CLUSTERED  ([RowID])
GO

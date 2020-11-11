CREATE TABLE [dbo].[CashLoanLitigate]
(
[RowID] [bigint] NOT NULL,
[RefNo] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[CrtTimestamp] [datetime2] NOT NULL CONSTRAINT [DF_CashLoanLitigate_CrtTimestamp] DEFAULT ([dbo].[fnUTC8Now]()),
[LitigateStartDate] [date] NOT NULL,
[LitigateEndDate] [date] NULL,
[CaseLocation] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CashLoanLitigate_CaseLocation] DEFAULT (''),
[CaseRefNo] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CashLoanLitigate_CaseRefNo] DEFAULT (''),
[LitigateRemark] [nvarchar] (2000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[LawFirm] [nvarchar] (2000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[LoanCertCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[LoanCertAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_CashLoanLitigate_LoanCertAmt] DEFAULT ((0)),
[CaseInterestCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[CaseInterestAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_CashLoanLitigate_CaseInterestAmt] DEFAULT ((0)),
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CashLoanLitigate_RecStatus] DEFAULT ('A'),
[UpdBy] [bigint] NOT NULL CONSTRAINT [DF_CashLoanLitigate_UpdBy] DEFAULT ((1000000000)),
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF_CashLoanLitigate_UpdDT] DEFAULT ([dbo].[fnUTC8Now]())
)
GO

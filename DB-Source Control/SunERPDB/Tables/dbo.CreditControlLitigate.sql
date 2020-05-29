CREATE TABLE [dbo].[CreditControlLitigate]
(
[RowID] [bigint] NOT NULL CONSTRAINT [DF_CreditControlLitigate_RowID] DEFAULT ((0)),
[CompNo] [int] NOT NULL CONSTRAINT [DF_CreditControlLitigate_CompNo] DEFAULT ((0)),
[CageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CreditControlLitigate_CageCodeIn] DEFAULT (''),
[CrtTimestamp] [datetime2] NOT NULL CONSTRAINT [DF_CreditControlLitigate_CrtTimestamp] DEFAULT ([dbo].[fnUTC8Now]()),
[AgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CreditControlLitigate_AgentCodeIn] DEFAULT (''),
[LitigateStartDate] [date] NOT NULL CONSTRAINT [DF_CreditControlLitigate_LitigateStartDate] DEFAULT ([dbo].[fnUTC8Now]()),
[LitigateEndDate] [date] NULL,
[CaseLocation] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CreditControlLitigate_CaseLocation] DEFAULT (''),
[CaseRefNo] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CreditControlLitigate_CaseRefNo] DEFAULT (''),
[LitigateRemark] [nvarchar] (2000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CreditControlLitigate_LitigateRemark] DEFAULT (''),
[LawFirm] [nvarchar] (2000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CreditControlLitigate_LawFirm] DEFAULT (''),
[LoanCertCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CreditControlLitigate_LoanCertCurrCode] DEFAULT (''),
[LoanCertAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_CreditControlLitigate_LoanCertAmt] DEFAULT ((0)),
[CaseInterestCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CreditControlLitigate_CaseInterestCurrCode] DEFAULT (''),
[CaseInterestAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_CreditControlLitigate_CaseInterestAmt] DEFAULT ((0)),
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CreditControlLitigate_RecStatus] DEFAULT ('A'),
[UpdBy] [bigint] NOT NULL CONSTRAINT [DF_CreditControlLitigate_UpdBy] DEFAULT ((0)),
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF_CreditControlLitigate_UpdDT] DEFAULT ([dbo].[fnUTC8Now]())
)
GO
ALTER TABLE [dbo].[CreditControlLitigate] ADD CONSTRAINT [PK_CreditControlLitigate] PRIMARY KEY CLUSTERED  ([RowID])
GO
CREATE NONCLUSTERED INDEX [CreditControlLitigate_idx01] ON [dbo].[CreditControlLitigate] ([AgentCodeIn], [LitigateStartDate]) INCLUDE ([CrtTimestamp], [LitigateEndDate], [RecStatus])
GO

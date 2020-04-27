CREATE TABLE [dbo].[CreditApplicationActionLog]
(
[RowID] [bigint] NOT NULL,
[CreditApplicationRID] [bigint] NOT NULL,
[CreditTranRID] [bigint] NULL,
[RefNo] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[CurDateTime] [datetime2] NOT NULL,
[CreatedBy] [bigint] NOT NULL,
[AgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[CreditType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[EffectiveDate] [date] NOT NULL,
[CreditExpiryDate] [date] NULL,
[AppliedAmt] [numeric] (18, 4) NOT NULL,
[CurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[AppliedReason] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[ExaminedReason] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[ExaminedDt] [datetime2] NULL,
[ExaminedBy] [bigint] NULL,
[UpdDt] [datetime2] NOT NULL,
[UpdBy] [bigint] NOT NULL,
[UUID] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__CreditAppl__UUID__6C066227] DEFAULT (''),
[AppliedDt] [datetime2] NULL,
[AppliedBy] [bigint] NULL,
[CageRemark] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[CageBy] [bigint] NULL,
[CageDt] [datetime2] NULL,
[NoticeGrp] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[CreditApplicationActionLog] ADD CONSTRAINT [PK__CreditAp__FFEE74512F5966B3] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

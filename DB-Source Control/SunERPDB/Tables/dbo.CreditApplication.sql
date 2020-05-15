CREATE TABLE [dbo].[CreditApplication]
(
[RowID] [bigint] NOT NULL,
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
[AppliedDt] [datetime2] NULL,
[AppliedBy] [bigint] NULL,
[CageRemark] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[CageBy] [bigint] NULL,
[CageDt] [datetime2] NULL,
[NoticeGrp] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[CreditApplication] ADD CONSTRAINT [PK__CreditAp__FFEE7451D5BF8952] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
EXEC sp_addextendedproperty N'MS_Description', N'[W: REVIEWING, P:PENDING, A:APPROVED, R:REJECTED, C:CANCELLED, M:CAGECOMPLETE, T:CAGECANCEL', 'SCHEMA', N'dbo', 'TABLE', N'CreditApplication', 'COLUMN', N'RecStatus'
GO

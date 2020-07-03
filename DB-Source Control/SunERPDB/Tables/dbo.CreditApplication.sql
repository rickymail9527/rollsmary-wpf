CREATE TABLE [dbo].[CreditApplication]
(
[RowID] [bigint] NOT NULL,
[CreditTranRID] [bigint] NULL,
[RefNo] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__CreditApp__RefNo__075B0D8F] DEFAULT (''),
[CurDateTime] [datetime2] NOT NULL CONSTRAINT [DF__CreditApp__CurDa__7AF536AA] DEFAULT (getdate()),
[CreatedBy] [bigint] NOT NULL CONSTRAINT [DF__CreditApp__Creat__7BE95AE3] DEFAULT ((0)),
[AgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__CreditApp__Agent__7CDD7F1C] DEFAULT (''),
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__CreditApp__RecSt__7DD1A355] DEFAULT (''),
[CreditType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__CreditApp__Credi__7EC5C78E] DEFAULT (''),
[CreditExpiryDate] [date] NULL,
[AppliedAmt] [numeric] (18, 4) NULL,
[CurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[AppliedReason] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__CreditApp__Appli__7FB9EBC7] DEFAULT (''),
[ExaminedReason] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[ExaminedDt] [datetime2] NULL,
[ExaminedBy] [bigint] NULL,
[UpdDt] [datetime2] NOT NULL CONSTRAINT [DF__CreditApp__UpdDt__038A7CAB] DEFAULT (getdate()),
[UpdBy] [bigint] NOT NULL CONSTRAINT [DF__CreditApp__UpdBy__047EA0E4] DEFAULT ((0)),
[AppliedDt] [datetime2] NULL CONSTRAINT [DF__CreditApp__Appli__0572C51D] DEFAULT (getdate()),
[AppliedBy] [bigint] NULL CONSTRAINT [DF__CreditApp__Appli__0666E956] DEFAULT ((0)),
[CageRemark] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[CageBy] [bigint] NULL,
[CageDt] [datetime2] NULL,
[NoticeGrp] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[EffectiveDate] [date] NULL
)
GO
ALTER TABLE [dbo].[CreditApplication] ADD CONSTRAINT [PK__CreditAp__FFEE7451D5BF8952] PRIMARY KEY CLUSTERED  ([RowID])
GO
EXEC sp_addextendedproperty N'MS_Description', N'[W: REVIEWING, P:PENDING, A:APPROVED, R:REJECTED, C:CANCELLED, M:CAGECOMPLETE, T:CAGECANCEL', 'SCHEMA', N'dbo', 'TABLE', N'CreditApplication', 'COLUMN', N'RecStatus'
GO

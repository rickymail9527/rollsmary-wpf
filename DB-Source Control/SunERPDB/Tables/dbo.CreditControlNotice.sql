CREATE TABLE [dbo].[CreditControlNotice]
(
[RowID] [bigint] NOT NULL CONSTRAINT [DF_CreditControlNotice_RowID] DEFAULT ((0)),
[CompNo] [int] NOT NULL CONSTRAINT [DF_CreditControlNotice_CompNo] DEFAULT ((0)),
[CageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CreditControlNotice_CageCodeIn] DEFAULT (''),
[CrtTimestamp] [datetime2] NOT NULL CONSTRAINT [DF_CreditControlNotice_CrtTimestamp] DEFAULT ([dbo].[fnUTC8Now]()),
[AgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CreditControlNotice_AgentCodeIn] DEFAULT (''),
[NoticeGrp] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CreditControlNotice_NoticeGrp] DEFAULT (''),
[Notice] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CreditControlNotice_Notice] DEFAULT (''),
[NoticeDate] [date] NOT NULL CONSTRAINT [DF_CreditControlNotice_NoticeDate] DEFAULT (''),
[ApprovalRemark] [nvarchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CreditControlNotice_NoticeRemark] DEFAULT (''),
[ApprovalStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CreditControlNotice_ApprovalStatus] DEFAULT ('P'),
[ApprovedBy] [bigint] NOT NULL CONSTRAINT [DF_CreditControlNotice_ApprovedBy] DEFAULT ((0)),
[UpdBy] [bigint] NOT NULL CONSTRAINT [DF_CreditControlNotice_UpdBy] DEFAULT ((0)),
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF_CreditControlNotice_UpdDT] DEFAULT ([dbo].[fnUTC8Now]()),
[NoticeTitle] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CreditControlNotice_NoticeTitle] DEFAULT (''),
[ApproverSuggestion] [nvarchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CreditControlNotice_ApproverSuggestion] DEFAULT (''),
[SupervisorSuggestion] [nvarchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CreditControlNotice_SupervisorSuggestion] DEFAULT (''),
[SupervisorStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CreditControlNotice_SupervisorStatus] DEFAULT ('P'),
[PresidentSuggestion] [nvarchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CreditControlNotice_PresidentSuggestion] DEFAULT (''),
[RecType] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CreditControlNotice_RecType] DEFAULT ('')
)
GO
ALTER TABLE [dbo].[CreditControlNotice] ADD CONSTRAINT [PK_CreditControlNotice] PRIMARY KEY CLUSTERED  ([RowID])
GO
CREATE NONCLUSTERED INDEX [CreditControlNotice_idx01] ON [dbo].[CreditControlNotice] ([AgentCodeIn]) INCLUDE ([ApprovalStatus], [CrtTimestamp], [SupervisorStatus])
GO

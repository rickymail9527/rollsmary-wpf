CREATE TABLE [dbo].[CreditControlNoticeActionLog]
(
[RowID] [bigint] NOT NULL CONSTRAINT [DF_CreditControlNoticeActionLog_RowID] DEFAULT ((0)),
[CreditControlNoticeRID] [bigint] NOT NULL,
[CompNo] [int] NOT NULL CONSTRAINT [DF_CreditControlNoticeActionLog_CompNo] DEFAULT ((0)),
[CageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CreditControlNoticeActionLog_CageCodeIn] DEFAULT (''),
[CrtTimestamp] [datetime2] NOT NULL CONSTRAINT [DF_CreditControlNoticeActionLog_CrtTimestamp] DEFAULT ([dbo].[fnUTC8Now]()),
[AgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CreditControlNoticeActionLog_AgentCodeIn] DEFAULT (''),
[NoticeGrp] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CreditControlNoticeActionLog_NoticeGrp] DEFAULT (''),
[Notice] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CreditControlNoticeActionLog_Notice] DEFAULT (''),
[NoticeDate] [date] NOT NULL CONSTRAINT [DF_CreditControlNoticeActionLog_NoticeDate] DEFAULT (''),
[ApprovalRemark] [nvarchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CreditControlNoticeActionLog_NoticeRemark] DEFAULT (''),
[ApprovalStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CreditControlNoticeActionLog_ApprovalStatus] DEFAULT ('P'),
[ApprovedBy] [bigint] NOT NULL CONSTRAINT [DF_CreditControlNoticeActionLog_ApprovedBy] DEFAULT ((0)),
[UpdBy] [bigint] NOT NULL CONSTRAINT [DF_CreditControlNoticeActionLog_UpdBy] DEFAULT ((0)),
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF_CreditControlNoticeActionLog_UpdDT] DEFAULT ([dbo].[fnUTC8Now]()),
[NoticeTitle] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CreditControlNoticeActionLog_NoticeTitle] DEFAULT (''),
[ApproverSuggestion] [nvarchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CreditControlNoticeActionLog_ApproverSuggestion] DEFAULT (''),
[SupervisorSuggestion] [nvarchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CreditControlNoticeActionLog_SupervisorSuggestion] DEFAULT (''),
[SupervisorStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CreditControlNoticeActionLog_SupervisorStatus] DEFAULT ('P'),
[PresidentSuggestion] [nvarchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CreditControlNoticeActionLog_PresidentSuggestion] DEFAULT (''),
[UUID] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__CreditCont__UUID__391C8655] DEFAULT ('')
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[CreditControlNoticeActionLog] ADD CONSTRAINT [PK_CreditControlNoticeActionLog] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
EXEC sp_addextendedproperty N'MS_Description', N'A,T,P', 'SCHEMA', N'dbo', 'TABLE', N'CreditControlNoticeActionLog', 'COLUMN', N'ApprovalStatus'
GO

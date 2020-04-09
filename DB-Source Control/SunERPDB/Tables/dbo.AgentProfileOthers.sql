CREATE TABLE [dbo].[AgentProfileOthers]
(
[RowID] [bigint] NOT NULL,
[CrtTimestamp] [datetime2] NOT NULL CONSTRAINT [DF_AgentProfileOthers_CrtTimestamp] DEFAULT ([dbo].[fnUTC8Now]()),
[AgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileOthers_AgentCodeIn] DEFAULT (''),
[UseDefaultSet] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileOthers_UseDefaultSet] DEFAULT (''),
[CallBeforeIOU] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileOthers_CallBeforeIOU] DEFAULT (''),
[CreditAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_AgentProfileOthers_CreditAmt] DEFAULT ((0)),
[CreditDay] [int] NOT NULL CONSTRAINT [DF_AgentProfileOthers_CreditDay] DEFAULT ((0)),
[ReceivePromoSMS] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileOthers_ReceivePromoSMS] DEFAULT (''),
[AllowChipInvoice] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileOthers_AllowChipInvoice] DEFAULT (''),
[AllowWithdrawWin] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileOthers_AllowWithdrawWin] DEFAULT (''),
[NotifyRollingCash] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileOthers_NotifyRollingCash] DEFAULT (''),
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileOthers_RecStatus] DEFAULT ('A'),
[UpdBy] [bigint] NOT NULL CONSTRAINT [DF_AgentProfileOthers_UpdBy] DEFAULT ((0)),
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF_AgentProfileOthers_UpdDT] DEFAULT ([dbo].[fnUTC8Now]()),
[MthEndComm] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_AgentProfileOthers_MthEndComm] DEFAULT ((0)),
[MthEndSharePoint] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_AgentProfileOthers_MthEndSharePoint] DEFAULT ((0)),
[MthEndNoSharePoint] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_AgentProfileOthers_MthEndNoSharePoint] DEFAULT ((0))
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[AgentProfileOthers] ADD CONSTRAINT [PK_AgentProfileOthers] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

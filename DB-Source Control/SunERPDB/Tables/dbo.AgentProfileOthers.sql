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
[MthEndComm] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_AgentProfileOthers_MthEndComm] DEFAULT ((0)),
[MthEndSharePoint] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_AgentProfileOthers_MthEndSharePoint] DEFAULT ((0)),
[MthEndNoSharePoint] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_AgentProfileOthers_MthEndNoSharePoint] DEFAULT ((0)),
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileOthers_RecStatus] DEFAULT ('A'),
[UpdBy] [bigint] NOT NULL CONSTRAINT [DF_AgentProfileOthers_UpdBy] DEFAULT ((0)),
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF_AgentProfileOthers_UpdDT] DEFAULT ([dbo].[fnUTC8Now]())
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[AgentProfileOthers] ADD CONSTRAINT [PK_AgentProfileOthers] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
EXEC sp_addextendedproperty N'MS_Description', N'代理 ', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileOthers', 'COLUMN', N'AgentCodeIn'
GO
EXEC sp_addextendedproperty N'MS_Description', N'下線帳房暫存', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileOthers', 'COLUMN', N'AllowChipInvoice'
GO
EXEC sp_addextendedproperty N'MS_Description', N'下線提取贏錢', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileOthers', 'COLUMN', N'AllowWithdrawWin'
GO
EXEC sp_addextendedproperty N'MS_Description', N'貸款必須電話通知', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileOthers', 'COLUMN', N'CallBeforeIOU'
GO
EXEC sp_addextendedproperty N'MS_Description', N'下線借款批額', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileOthers', 'COLUMN', N'CreditAmt'
GO
EXEC sp_addextendedproperty N'MS_Description', N'下線免息天期', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileOthers', 'COLUMN', N'CreditDay'
GO
EXEC sp_addextendedproperty N'MS_Description', N'月結抽取佣金', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileOthers', 'COLUMN', N'MthEndComm'
GO
EXEC sp_addextendedproperty N'MS_Description', N'月結給予不共通積分', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileOthers', 'COLUMN', N'MthEndNoSharePoint'
GO
EXEC sp_addextendedproperty N'MS_Description', N'月結給予共通積分', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileOthers', 'COLUMN', N'MthEndSharePoint'
GO
EXEC sp_addextendedproperty N'MS_Description', N'接收現金出碼SMS', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileOthers', 'COLUMN', N'NotifyRollingCash'
GO
EXEC sp_addextendedproperty N'MS_Description', N'下線接收公司推廣訊息Y/N', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileOthers', 'COLUMN', N'ReceivePromoSMS'
GO
EXEC sp_addextendedproperty N'MS_Description', N'A/T', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileOthers', 'COLUMN', N'RecStatus'
GO
EXEC sp_addextendedproperty N'MS_Description', N'Agent Profile相關設定', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileOthers', 'COLUMN', N'RowID'
GO
EXEC sp_addextendedproperty N'MS_Description', N'下線預設條件Y/N(Y代理預設給下線,  N上線設置給自己)', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileOthers', 'COLUMN', N'UseDefaultSet'
GO

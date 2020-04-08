CREATE TABLE [dbo].[eApiAuthTran]
(
[RowID] [bigint] NOT NULL,
[wType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wProcessType] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eApiAuthTran_wProcessType] DEFAULT (''),
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAgentCodeIn_Auth] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eApiAuthTran_wAgentCodeIn_Auth] DEFAULT (''),
[wCurDateTime] [datetime2] NOT NULL,
[wReferGuid] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wGuid] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eApiAuthTran_wGuid] DEFAULT (''),
[wOneTimePassword] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eApiAuthTran_wOneTimePassword] DEFAULT (''),
[wStatus] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wFailCnt] [int] NOT NULL CONSTRAINT [DF_eApiAuthTran_wFailCnt] DEFAULT ((0)),
[wIVRFailCnt] [int] NOT NULL CONSTRAINT [DF_eApiAuthTran_wSysFailCnt] DEFAULT ((0)),
[wSysFailCnt] [int] NOT NULL CONSTRAINT [DF_eApiAuthTran_wSysFailCnt1] DEFAULT ((0)),
[wResetOTPCnt] [int] NOT NULL CONSTRAINT [DF_eApiAuthTran_wOTPResetCnt] DEFAULT ((0))
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[eApiAuthTran] ADD CONSTRAINT [PK_eApiAuthTran] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [PI_eApiAuthTran01] ON [dbo].[eApiAuthTran] ([wAgentCodeIn]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_eApiAuthTran02] ON [dbo].[eApiAuthTran] ([wReferGuid]) INCLUDE ([RowID], [wType]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
EXEC sp_addextendedproperty N'MS_Description', N'(Empty) -  錯
IVR_CHANGE - 修改 IVR 密碼
IVR_PARTIAL - 認證
IVR_PARTIAL_CHANGE - 認證後修改 IVR 密碼
IVR_RESET - RESET IVR (無用)
SETEXPTRANSFER - 綜合理財, 轉帳
SETEXPTRANSFER_V2 - 綜合理財, 轉帳 V2
SETTRANSFERCENTRE - 綜合理財
SYNC_EXPENSE - 消費預訂
SYNC_EXPENSE_V2 - 消費預訂 V2', 'SCHEMA', N'dbo', 'TABLE', N'eApiAuthTran', 'COLUMN', N'wProcessType'
GO
EXEC sp_addextendedproperty N'MS_Description', N'Reset One Time Password Counter', 'SCHEMA', N'dbo', 'TABLE', N'eApiAuthTran', 'COLUMN', N'wResetOTPCnt'
GO
EXEC sp_addextendedproperty N'MS_Description', N'C=Closed, O=Open, F=Fail', 'SCHEMA', N'dbo', 'TABLE', N'eApiAuthTran', 'COLUMN', N'wStatus'
GO

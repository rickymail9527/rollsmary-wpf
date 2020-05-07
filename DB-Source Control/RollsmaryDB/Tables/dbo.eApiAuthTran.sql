CREATE TABLE [dbo].[eApiAuthTran]
(
[RowID] [bigint] NOT NULL,
[wType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wProcessType] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eApiAuthT__wProc__389D6368] DEFAULT (''),
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAgentCodeIn_Auth] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eApiAuthT__wAgen__399187A1] DEFAULT (''),
[wCurDateTime] [datetime2] NOT NULL,
[wReferGuid] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wGuid] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eApiAuthT__wGuid__3A85ABDA] DEFAULT (''),
[wOneTimePassword] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eApiAuthT__wOneT__3B79D013] DEFAULT (''),
[wStatus] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wFailCnt] [int] NOT NULL CONSTRAINT [DF__eApiAuthT__wFail__3C6DF44C] DEFAULT ((0)),
[wSysFailCnt] [int] NOT NULL CONSTRAINT [DF__eApiAuthT__wSysF__3D621885] DEFAULT ((0)),
[wResetOTPCnt] [int] NOT NULL CONSTRAINT [DF_eApiAuthTran_wOTPResetCnt] DEFAULT ((0)),
[wIVRFailCnt] [int] NOT NULL CONSTRAINT [DF_eApiAuthTran_wSysFailCnt] DEFAULT ((0))
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eApiAuthTran] ADD CONSTRAINT [PK_eApiAuthTran] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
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

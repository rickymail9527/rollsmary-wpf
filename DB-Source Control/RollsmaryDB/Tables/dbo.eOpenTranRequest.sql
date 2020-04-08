CREATE TABLE [dbo].[eOpenTranRequest]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL CONSTRAINT [DF_eOpenTranRequest_wCompNo] DEFAULT ((0)),
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCurDateTime] [datetime2] NOT NULL,
[wTranType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eOpenTranRequest_wTranType] DEFAULT (''),
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eOpenTranRequest_wAgentCodeIn] DEFAULT (''),
[wCustomerRid] [bigint] NOT NULL CONSTRAINT [DF_eOpenTranRequest_wCustomerRid] DEFAULT ((0)),
[wMDUsrRid] [bigint] NOT NULL CONSTRAINT [DF_eOpenTranRequest_wMDUsrRid] DEFAULT ((0)),
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eOpenTranRequest_wStatus] DEFAULT ('P'),
[wRemark] [nvarchar] (2000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eOpenTranRequest_wRemark] DEFAULT (''),
[wSysRemark] [nvarchar] (2000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eOpenTranRequest_wCurrCode] DEFAULT (''),
[wAmount] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eOpenTranRequest_wAmount] DEFAULT ((0)),
[wAction] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eOpenTranRequest_wAction] DEFAULT (''),
[wOperator] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eOpenTranRequest_wOperator] DEFAULT (''),
[wShowType] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eOpenTranRequest_wShowType] DEFAULT (''),
[wIsRead] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eOpenTranRequest_wIsRead] DEFAULT ('N'),
[wIsIVR] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eOpenTranRequest_wIsIVR] DEFAULT ('N'),
[wIVRAuthBy] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eOpenTranRequest_wIVRAuthBy] DEFAULT (''),
[wIVRAuthDt] [datetime2] NOT NULL,
[wCageAuthBy] [bigint] NULL,
[wGUID] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eOpenTranRequest_wGUID] DEFAULT (''),
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wCageUpdBy] [bigint] NULL,
[wCageUpdDt] [datetime2] NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eOpenTranRequest] ADD CONSTRAINT [PK_eOpenTranRequest] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [eOpenTranRequest_01_wAgentCodeIn] ON [dbo].[eOpenTranRequest] ([wAgentCodeIn]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [eOpenTranRequest_02_Date] ON [dbo].[eOpenTranRequest] ([wCurDateTime]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [eOpenTranRequest_03_TranType] ON [dbo].[eOpenTranRequest] ([wTranType], [wAction], [wOperator], [wCurDateTime]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
EXEC sp_addextendedproperty N'MS_Description', N'DEPOSIT (存款)
- STORE (存款) / RETURN_M (回M)

WITHDRAWAL (取款)
- CASH (現金) / CASHCHIP (現碼) / RETURN_M (回M)

CHECKIN (開數)
- IOU (出M) / TEMPSTORE (取暫存) / CASH (現金) / CHIPB (存卡)', 'SCHEMA', N'dbo', 'TABLE', N'eOpenTranRequest', 'COLUMN', N'wAction'
GO
EXEC sp_addextendedproperty N'MS_Description', N'是否做了密碼認證', 'SCHEMA', N'dbo', 'TABLE', N'eOpenTranRequest', 'COLUMN', N'wIsIVR'
GO
EXEC sp_addextendedproperty N'MS_Description', N'是否已讀', 'SCHEMA', N'dbo', 'TABLE', N'eOpenTranRequest', 'COLUMN', N'wIsRead'
GO
EXEC sp_addextendedproperty N'MS_Description', N'CUST (客人) / OWNER (戶主 or 受權人)', 'SCHEMA', N'dbo', 'TABLE', N'eOpenTranRequest', 'COLUMN', N'wOperator'
GO
EXEC sp_addextendedproperty N'MS_Description', N'P (準備中) / O (跟進中) / C (已完成) / R (已拒絕)', 'SCHEMA', N'dbo', 'TABLE', N'eOpenTranRequest', 'COLUMN', N'wStatus'
GO
EXEC sp_addextendedproperty N'MS_Description', N'PAYCOMM (出佣) / DEPOSIT (存款) / WITHDRAWAL (取款) / TRANSFER (轉賬) / CHECKIN (開數) / CHECKOUT (離場)', 'SCHEMA', N'dbo', 'TABLE', N'eOpenTranRequest', 'COLUMN', N'wTranType'
GO

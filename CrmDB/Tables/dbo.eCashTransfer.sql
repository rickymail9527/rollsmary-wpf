CREATE TABLE [dbo].[eCashTransfer]
(
[RowID] [bigint] NOT NULL,
[wRefNo] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wInCounterRid] [bigint] NOT NULL,
[wInAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wOutAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wIsAuthorized] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eCashTransfer_wIsAuthorizedTransfer] DEFAULT ('N'),
[wInCurrCd] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eCashTransfer_wInCurrCd] DEFAULT (''),
[wOutCurrCd] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wInCurrRate] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eCashTransfer_wInCurrRate] DEFAULT ((0)),
[wOutCurrRate] [numeric] (18, 4) NOT NULL,
[wInAmount] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eCashTransfer_wInAmount] DEFAULT ((0)),
[wOutAmount] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eCashTransfer_wAmount] DEFAULT ((0)),
[wIsAutoAdjust] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eCashTransfer_wIsAutoAdjust] DEFAULT ('Y'),
[wTranDt] [datetime2] NULL,
[wRollexCompNo] [int] NOT NULL CONSTRAINT [DF_eCashTransfer_wRollexCompNo] DEFAULT ((0)),
[wDepositor] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eCashTransfer_wDepositor] DEFAULT (''),
[wRemark] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eCashTransfer_wStatus] DEFAULT ('A'),
[wCashTransferStatus] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wTransferGUID] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRelatedBookingRefNo] [varchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCrtBy] [bigint] NOT NULL,
[wCrtDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wIsByPass] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eCashTransfer_wIsByPass] DEFAULT ('N'),
[wIsIVRProcess] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eCashTransfer_wIsIVRProcess] DEFAULT ('Y'),
[wExchangeFxRate] [numeric] (12, 6) NOT NULL CONSTRAINT [DF__eCashTran__wExch__173AD8EF] DEFAULT ((0))
) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[eCashTransfer] ADD CONSTRAINT [PK_eCashTransfer] PRIMARY KEY CLUSTERED  ([RowID]) ON [CRM_DATA]
GO
EXEC sp_addextendedproperty N'MS_Description', N'貨幣轉換率', 'SCHEMA', N'dbo', 'TABLE', N'eCashTransfer', 'COLUMN', N'wExchangeFxRate'
GO
EXEC sp_addextendedproperty N'MS_Description', N'跳過戶口認證', 'SCHEMA', N'dbo', 'TABLE', N'eCashTransfer', 'COLUMN', N'wIsByPass'
GO
EXEC sp_addextendedproperty N'MS_Description', N'電話認證', 'SCHEMA', N'dbo', 'TABLE', N'eCashTransfer', 'COLUMN', N'wIsIVRProcess'
GO

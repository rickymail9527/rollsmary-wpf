CREATE TABLE [dbo].[eRemittanceTran]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wRefNo] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eRemittanceTran_wRefNo] DEFAULT (''),
[wCompNo] [int] NOT NULL,
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCurDateTime] [datetime2] NOT NULL CONSTRAINT [DF__eRemittan__wCurD__7A92169B] DEFAULT ([dbo].[fnUTC8Now]()),
[wDate] [date] NOT NULL,
[wShift] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wTranType] [char] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wFromCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAmount] [numeric] (18, 4) NOT NULL,
[wFromFxRate] [numeric] (12, 6) NOT NULL,
[wFromFxRateDiv] [numeric] (12, 6) NOT NULL,
[wToCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wHandlingRate] [numeric] (18, 4) NULL,
[wHandlingAmt] [numeric] (18, 4) NULL,
[wTrasferredAmt] [numeric] (18, 4) NOT NULL,
[wSysRemark] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eRemittan__wRema__521D3E49] DEFAULT (''),
[wPeriodCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__eRemittan__wUpdD__7B863AD4] DEFAULT ([dbo].[fnUTC8Now]()),
[wInputDate] [date] NOT NULL,
[wLocation] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eRemittan__wLoca__75C66D39] DEFAULT (''),
[wStore] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eRemittan__wStor__76BA9172] DEFAULT (''),
[wRemark] [nvarchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eRemittan__wAgen__77AEB5AB] DEFAULT (''),
[wIsVoid] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eRemittanceTran_wActive] DEFAULT ('N'),
[wExchangeStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eRemittanceTran_wExchangeStatus] DEFAULT ('N'),
[wAuthBy] [bigint] NULL,
[wGuid] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wMoneyChanger] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eRemittanceTran_wMoneyChanger] DEFAULT ('')
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[eRemittanceTran] ADD CONSTRAINT [PK_eRemittanceTran] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [PI_eRemittanceTran_01] ON [dbo].[eRemittanceTran] ([wGuid]) INCLUDE ([RowID]) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_eRemittanceTran_02] ON [dbo].[eRemittanceTran] ([wIsVoid]) INCLUDE ([wAgentCodeIn], [wCageCodeIn], [wCompNo], [wExchangeStatus], [wFromCurrCode], [wInputDate], [wRefNo], [wToCurrCode], [wTranType]) ON [OLTP_IFG]
GO
EXEC sp_addextendedproperty N'MS_Description', N'''Y''- Active/''N''', 'SCHEMA', N'dbo', 'TABLE', N'eRemittanceTran', 'COLUMN', N'wIsVoid'
GO
EXEC sp_addextendedproperty N'MS_Description', N'地區', 'SCHEMA', N'dbo', 'TABLE', N'eRemittanceTran', 'COLUMN', N'wLocation'
GO
EXEC sp_addextendedproperty N'MS_Description', N'匯款記錄 - 交易編號', 'SCHEMA', N'dbo', 'TABLE', N'eRemittanceTran', 'COLUMN', N'wRefNo'
GO
EXEC sp_addextendedproperty N'MS_Description', N'備註', 'SCHEMA', N'dbo', 'TABLE', N'eRemittanceTran', 'COLUMN', N'wRemark'
GO
EXEC sp_addextendedproperty N'MS_Description', N'內部卡', 'SCHEMA', N'dbo', 'TABLE', N'eRemittanceTran', 'COLUMN', N'wStore'
GO
EXEC sp_addextendedproperty N'MS_Description', N'內部備註', 'SCHEMA', N'dbo', 'TABLE', N'eRemittanceTran', 'COLUMN', N'wSysRemark'
GO

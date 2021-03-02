CREATE TABLE [dbo].[eRemittanceTran]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wCompNo] [int] NOT NULL,
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCurDateTime] [datetime2] NOT NULL CONSTRAINT [DF__eRemittan__wCurD__259319E7] DEFAULT ([dbo].[fnUTC8Now]()),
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
[wRemark] [nvarchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eRemittan__wAgen__77AEB5AB] DEFAULT (''),
[wPeriodCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__eRemittan__wUpdD__277B6259] DEFAULT ([dbo].[fnUTC8Now]()),
[wInputDate] [date] NOT NULL,
[wSysRemark] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eRemittan__wRema__521D3E49] DEFAULT (''),
[wLocation] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eRemittan__wLoca__75C66D39] DEFAULT (''),
[wStore] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eRemittan__wStor__76BA9172] DEFAULT (''),
[wIsVoid] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__tmp_rg_xx__wIsVo__2CB6AF70] DEFAULT ('N'),
[wRefNo] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eRemittanceTran_wRefNo] DEFAULT (''),
[wExchangeStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eRemittan__wExch__552EB51E] DEFAULT ('N'),
[wAuthBy] [bigint] NULL,
[wGuid] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wMoneyChanger] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eRemittanceTran_wMoneyChanger] DEFAULT ('')
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eRemittanceTran] ADD CONSTRAINT [PK_eRemittanceTran] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [PI_eRemittanceTran_01] ON [dbo].[eRemittanceTran] ([wGuid]) INCLUDE ([RowID]) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_eRemittanceTran_02] ON [dbo].[eRemittanceTran] ([wIsVoid]) INCLUDE ([wAgentCodeIn], [wCageCodeIn], [wCompNo], [wExchangeStatus], [wFromCurrCode], [wInputDate], [wRefNo], [wToCurrCode], [wTranType]) ON [OLTP_IFG]
GO

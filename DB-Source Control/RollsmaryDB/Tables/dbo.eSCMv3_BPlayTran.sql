CREATE TABLE [dbo].[eSCMv3_BPlayTran]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL,
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCurDateTime] [datetime2] NOT NULL CONSTRAINT [DF__eSCMv3_BPlayTran__wCurD__26A5A303] DEFAULT ([dbo].[fnUTC8Now]()),
[wDate] [date] NOT NULL,
[wShift] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wPeriodCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wRefBPlayNo] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRefNo] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wSPIOURefNo] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCustomerRID] [bigint] NULL,
[wCustCName] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eSCMv3_BPlayTran__wCust__4EA8A765] DEFAULT (''),
[wBPlayType] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eSCMv3_BPlayTran__wStat__6D904E94] DEFAULT ('O'),
[wStatusSMS] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eSCMv3_BPlayTran__wStat__6E8472CD] DEFAULT (''),
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCapital] [numeric] (18, 4) NULL,
[wRolling] [numeric] (18, 4) NULL,
[wWinLoss] [numeric] (18, 4) NULL,
[wStartDate] [date] NULL,
[wEndDate] [date] NULL,
[wLastSeqNo] [int] NULL,
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__eSCMv3_BPlayTran__wUpdD__2799C73C] DEFAULT ([dbo].[fnUTC8Now]()),
[wCountryCode] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCustExtID] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF_eSCMv3_BPlayTran_wCustExtID] DEFAULT (''),
[wCustExtName] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF_eSCMv3_BPlayTran_wCustExtName] DEFAULT (''),
[wCompCommRate] [numeric] (18, 4) NULL CONSTRAINT [DF_eSCMv3_BPlayTran_wCompCommRate] DEFAULT ((0)),
[wCompDrinkRate] [numeric] (18, 4) NULL CONSTRAINT [DF_eSCMv3_BPlayTran_wCompDrinkCommRate] DEFAULT ((0)),
[wCompDiscountRebateRate] [numeric] (18, 4) NULL CONSTRAINT [DF_eSCMv3_BPlayTran_wCompDiscountRebate] DEFAULT ((0)),
[wCapLimit] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF_eSCMv3_BPlayTran_wCapLimit] DEFAULT ('N'),
[wGuarantor] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wExchangeStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCapLimitAmt] [numeric] (18, 4) NULL CONSTRAINT [DF_eSCMv3_BPlayTran_wCapLimitAmt] DEFAULT ((0)),
[wForeignType] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wForeignCommRate] [numeric] (18, 4) NULL,
[wIsSecretPlay] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF_eSCMv3_BPlayTran_vwBPlayTranDtl
wIsSecretPlay] DEFAULT ('N'),
[wIsMaxIOU] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eSCMv3_BPlayTran__wIsMa__592635D8] DEFAULT ('N'),
[wStoreLocal] [numeric] (18, 4) NULL,
[wLocalFxRate] [numeric] (12, 6) NULL,
[wLocalFxRateDiff] [numeric] (12, 6) NULL,
[wMaxIOUHoldAmt] [numeric] (18, 4) NULL,
[wIsStoreLocal] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eSCMv3_BPlayTran__wIsSt__5A1A5A11] DEFAULT ('N'),
[wTelbSessionID] [varchar] (35) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wTelebetRid] [bigint] NULL,
[wTelebetSessionID] [bigint] NULL,
[wExchangeCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eSCMv3_BPlayTran_wExChangeCurrCode] DEFAULT ('HKD'),
[wIOURtnDigit] [int] NOT NULL CONSTRAINT [DF_eSCMv3_BPlayTran_wIOURtnDigit] DEFAULT ('-2'),
[wRollSource] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eSCMv3_BP__wRoll__3DE7962A] DEFAULT (''),
[wIsDiffRate] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eSCMv3_BPlayTran_wIsDiffRate] DEFAULT ('N'),
[wRateType] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eSCMv3_BPlayTran_wRateType] DEFAULT ('D'),
[wSourceCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eSCMv3_BPlayTran_wSourceCurrCode] DEFAULT ('HKD'),
[wRewardCommRate] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eSCMv3_BPlayTran_wRewardCommRate] DEFAULT ('0'),
[wGuid] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eSCMv3_BPlayTran_wGuid] DEFAULT ('')
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[eSCMv3_BPlayTran] ADD CONSTRAINT [PK_eSCMv3_BPlayTran] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [PI_eSCMv3_BPlayTran02] ON [dbo].[eSCMv3_BPlayTran] ([wAgentCodeIn], [wRefNo]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_eSCMv3_BPlayTran03] ON [dbo].[eSCMv3_BPlayTran] ([wRefNo]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_eSCMv3_BPlayTran01] ON [dbo].[eSCMv3_BPlayTran] ([wTelbSessionID]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
EXEC sp_addextendedproperty N'MS_Description', N'Y = 可超額(無上限)
N = 不可超額(有上限)', 'SCHEMA', N'dbo', 'TABLE', N'eSCMv3_BPlayTran', 'COLUMN', N'wCapLimit'
GO
EXEC sp_addextendedproperty N'MS_Description', N'B數交易 還款數位 -4 = 萬位 -3 = 千位 -2 = 百位', 'SCHEMA', N'dbo', 'TABLE', N'eSCMv3_BPlayTran', 'COLUMN', N'wIOURtnDigit'
GO
EXEC sp_addextendedproperty N'MS_Description', N'Is Diff Comm Rate', 'SCHEMA', N'dbo', 'TABLE', N'eSCMv3_BPlayTran', 'COLUMN', N'wIsDiffRate'
GO

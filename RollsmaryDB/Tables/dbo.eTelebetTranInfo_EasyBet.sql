CREATE TABLE [dbo].[eTelebetTranInfo_EasyBet]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL CONSTRAINT [DF_eTelebetTranInfo_EasyBet_wCompNo] DEFAULT ((0)),
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eTelebetTranInfo_EasyBet_wCageCodeIn] DEFAULT (''),
[wCurDateTime] [datetime2] NOT NULL,
[wType] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eTelebetTranInfo_EasyBet_wType] DEFAULT (''),
[wDate] [date] NOT NULL,
[wYearMth] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eTelebetTranInfo_EasyBet_wYearMth] DEFAULT (''),
[wSessionID] [bigint] NOT NULL CONSTRAINT [DF_eTelebetTranInfo_EasyBet_wSessionID] DEFAULT ((0)),
[wSeqNo] [int] NOT NULL CONSTRAINT [DF_eTelebetTranInfo_EasyBet_wSeqNo] DEFAULT ((0)),
[wCapital] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eTelebetTranInfo_EasyBet_wCapital] DEFAULT ((0)),
[wCapital_C] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eTelebetTranInfo_EasyBet_wCapital_C] DEFAULT ((0)),
[wCapital_S] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eTelebetTranInfo_EasyBet_wCapital_S] DEFAULT ((0)),
[wCapital_I] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eTelebetTranInfo_EasyBet_wCapital_I] DEFAULT ((0)),
[wCapital_CI] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eTelebetTranInfo_EasyBet_wCapital_CI] DEFAULT ((0)),
[wCapital_MI] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eTelebetTranInfo_EasyBet_wCapital_MI] DEFAULT ((0)),
[wRolling] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eTelebetTranInfo_EasyBet_wRolling] DEFAULT ((0)),
[wTableCheckOutAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eTelebetTranInfo_EasyBet_wTableCheckOutAmt] DEFAULT ((0)),
[wWinLoss] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eTelebetTranInfo_EasyBet_wWinLoss] DEFAULT ((0)),
[wHasBet] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eTelebetTranInfo_EasyBet_wHasBet] DEFAULT ('N'),
[wHasFundIn] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eTelebetTranInfo_EasyBet_wHasFundIn] DEFAULT ('N'),
[wTips] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eTelebetTranInfo_EasyBet_wTips] DEFAULT ((0)),
[wPropsChipRollTranRid] [bigint] NOT NULL CONSTRAINT [DF_eTelebetTranInfo_EasyBet_wPropsChipRollTranRid] DEFAULT ((0)),
[wWithdrawal_Capital] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eTelebetTranInfo_EasyBet_wWithdrawal_Capital] DEFAULT ((0)),
[wWithdrawal_Win] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eTelebetTranInfo_EasyBet_wWithdrawal_Win] DEFAULT ((0))
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eTelebetTranInfo_EasyBet] ADD CONSTRAINT [PK_eTelebetTranInfo_EasyBet] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [PI_eTelebetTranInfo_EasyBet_01] ON [dbo].[eTelebetTranInfo_EasyBet] ([wType]) INCLUDE ([wCageCodeIn], [wCompNo], [wDate], [wSessionID]) ON [OLTP_IFG]
GO
EXEC sp_addextendedproperty N'MS_Description', N'[MTH_END_SETTLE]
月結DATA 就係 wCapital = SUM(wCapital_C, wCapital_S, wCapital_I, wCapital_CI, wCapital_MI), 需要交收ROLLING 數用

[DAY_END_SETTLE]
日結DATA CAPITAL 係講緊果日真係有做存入本金的數, 而RATIO 的就係累計, 冇用到黎交收ROLLING 的', 'SCHEMA', N'dbo', 'TABLE', N'eTelebetTranInfo_EasyBet', 'COLUMN', N'wCapital'
GO
EXEC sp_addextendedproperty N'MS_Description', N'有無投注?', 'SCHEMA', N'dbo', 'TABLE', N'eTelebetTranInfo_EasyBet', 'COLUMN', N'wHasBet'
GO
EXEC sp_addextendedproperty N'MS_Description', N'離臺數', 'SCHEMA', N'dbo', 'TABLE', N'eTelebetTranInfo_EasyBet', 'COLUMN', N'wTableCheckOutAmt'
GO
EXEC sp_addextendedproperty N'MS_Description', N'水錢', 'SCHEMA', N'dbo', 'TABLE', N'eTelebetTranInfo_EasyBet', 'COLUMN', N'wTips'
GO

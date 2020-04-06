CREATE TABLE [dbo].[eSettleTranInstantDtlSum]
(
[RowID] [bigint] NOT NULL,
[wSettleTranNo] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wTranType] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wSettleCompNo] [int] NULL,
[wRollType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wTableType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wPlayType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wChipCode] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCardCode] [nvarchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wShowType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wRolling] [numeric] (18, 4) NULL,
[wComm] [numeric] (18, 4) NULL,
[wCommCutOff] [numeric] (18, 4) NULL,
[wCommDiff] [numeric] (18, 4) NULL,
[wExpDeduct] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eSettleTranInstantDtlSum_wExpDeduct] DEFAULT ((0)),
[wBFExpDeduct] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eSettleTranInstantDtlSum_wBFExpDeduct] DEFAULT ((0)),
[wReferRID] [bigint] NULL,
[wType] [nvarchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wIsMthInterestRoll] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eSettleTr__wIsMt__6EF7DD6B] DEFAULT ('N'),
[wIsLocalCapital] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eSettleTr__wIsLo__6FEC01A4] DEFAULT ('N'),
[wFxRate] [numeric] (12, 6) NULL,
[wRefNoBPlay] [varchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wGuid] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eSettleTranInstantDtlSum_wGuid] DEFAULT (''),
[wItemCode] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eSettleTr__wItem__0C1FC2AC] DEFAULT (''),
[wRpt_Macau_Share_HKD] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eSettleTr__wRpt___7BB450B9] DEFAULT ((0)),
[wRpt_Macau_Share_CNY] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eSettleTr__wRpt___7CA874F2] DEFAULT ((0)),
[wRpt_Macau_NonShare_HKD] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eSettleTr__wRpt___7D9C992B] DEFAULT ((0)),
[wRpt_Macau_NonShare_CNY] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eSettleTr__wRpt___7E90BD64] DEFAULT ((0)),
[wRpt_Philip_HKD] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eSettleTr__wRpt___7F84E19D] DEFAULT ((0)),
[wRpt_Philip_CNY] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eSettleTr__wRpt___007905D6] DEFAULT ((0)),
[wRpt_Philip_PHP] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eSettleTr__wRpt___016D2A0F] DEFAULT ((0)),
[wRpt_Aust_AUD] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eSettleTr__wRpt___02614E48] DEFAULT ((0)),
[wRpt_Aust_HKD] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eSettleTr__wRpt___03557281] DEFAULT ((0)),
[wRpt_Aust_CNY] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eSettleTr__wRpt___044996BA] DEFAULT ((0)),
[wRpt_Korea_KRW] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eSettleTr__wRpt___053DBAF3] DEFAULT ((0)),
[wRpt_Korea_CNY] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eSettleTr__wRpt___0631DF2C] DEFAULT ((0)),
[wPt_LocationGrp] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eSettleTr__wPt_L__0EC7252D] DEFAULT (''),
[wPt_CurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eSettleTr__wPt_C__0FBB4966] DEFAULT (''),
[wPt_ShareAmount] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eSettleTr__wPt_S__10AF6D9F] DEFAULT ((0)),
[wPt_NonShareAmount] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eSettleTr__wPt_N__11A391D8] DEFAULT ((0)),
[wPt_SettleLocationGrp] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eSettleTr__wPt_S__1297B611] DEFAULT (''),
[wPt_FxRateDaily] [numeric] (12, 6) NOT NULL CONSTRAINT [DF__eSettleTr__wPt_F__138BDA4A] DEFAULT ((0)),
[wPt_DeductRatio] [numeric] (12, 6) NOT NULL CONSTRAINT [DF__eSettleTr__wPt_D__147FFE83] DEFAULT ((0)),
[wPt_SettleCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eSettleTr__wPt_S__157422BC] DEFAULT (''),
[wPt_ShareSettleAmount] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eSettleTr__wPt_S__166846F5] DEFAULT ((0)),
[wPt_NonShareSettleAmount] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eSettleTr__wPt_N__175C6B2E] DEFAULT ((0)),
[wCC_ToAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eSettleTranInstantDtlSum_wCC_ToAgentCodeIn] DEFAULT (''),
[wCC_ToSettleCompNo] [int] NOT NULL CONSTRAINT [DF_eSettleTranInstantDtlSum_wCC_ToSettleCompNo] DEFAULT ((0)),
[wCC_ToCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eSettleTranInstantDtlSum_wCC_ToCurrCode] DEFAULT (''),
[wCC_ToAmount] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eSettleTranInstantDtlSum_wCC_ToAmount] DEFAULT ((0)),
[wCommOrg] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eSettleTranInstantDtlSum_wCommOrg] DEFAULT ((0)),
[wCommRate] [numeric] (12, 6) NOT NULL CONSTRAINT [DF_eSettleTranInstantDtlSum_wCommRate] DEFAULT ((0)),
[wDrinkRate] [numeric] (12, 6) NOT NULL CONSTRAINT [DF_eSettleTranInstantDtlSum_wDrinkRate] DEFAULT ((0)),
[wRpt_Viet_HKD] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eSettleTranInstantDtlSum_wRpt_Viet_HKD] DEFAULT ((0)),
[wRpt_Viet_CNY] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eSettleTranInstantDtlSum_wRpt_Viet_HKD1] DEFAULT ((0)),
[wTelbSessionID] [bigint] NULL,
[wFxRateChip] [numeric] (12, 6) NOT NULL CONSTRAINT [DF_eSettleTranInstantDtlSum_wFxRateChip] DEFAULT ((1)),
[wSettleCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCC_ToSettleCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wRpt_Philip_TWD] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eSettleTranInstantDtlSum_wRpt_Philip_TWD] DEFAULT ((0)),
[wDrink] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eSettleTranInstantDtlSum_wDrink] DEFAULT ((0)),
[wDrinkCutOff] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eSettleTranInstantDtlSum_wDrinkCutOff] DEFAULT ((0)),
[wDrinkDiff] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eSettleTranInstantDtlSum_wDrinkDiff] DEFAULT ((0)),
[wRpt_Camb_HKD] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eSettleTranInstantDtlSum_wRpt_Camb_HKD] DEFAULT ((0)),
[wRpt_Camb_CNY] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eSettleTranInstantDtlSum_wRpt_Camb_CNY] DEFAULT ((0)),
[wRpt_Camb_USD] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eSettleTranInstantDtlSum_wRpt_Camb_USD] DEFAULT ((0)),
[wRpt_Macau_WynnShare_HKD] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eSettleTranInstantDtlSum_wRpt_Macau_WynnShare_HKD] DEFAULT ((0)),
[wRpt_Macau_WynnShare_CNY] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eSettleTranInstantDtlSum_wRpt_Macau_WynnShare_CNY] DEFAULT ((0)),
[wPt_IsWynnShare] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eSettleTranInstantDtlSum_wPt_IsWynnShare] DEFAULT ('N')
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[eSettleTranInstantDtlSum] ADD CONSTRAINT [PK_eSettleTranInstantDtlSum] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [idx_SettleTranNo_TranType] ON [dbo].[eSettleTranInstantDtlSum] ([wSettleTranNo], [wTranType]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
EXEC sp_addextendedproperty N'MS_Description', N'Commission To AgentCodeIn', 'SCHEMA', N'dbo', 'TABLE', N'eSettleTranInstantDtlSum', 'COLUMN', N'wCC_ToAgentCodeIn'
GO
EXEC sp_addextendedproperty N'MS_Description', N'Commission To Amount', 'SCHEMA', N'dbo', 'TABLE', N'eSettleTranInstantDtlSum', 'COLUMN', N'wCC_ToAmount'
GO
EXEC sp_addextendedproperty N'MS_Description', N'Commission in ChipTran', 'SCHEMA', N'dbo', 'TABLE', N'eSettleTranInstantDtlSum', 'COLUMN', N'wCC_ToCurrCode'
GO
EXEC sp_addextendedproperty N'MS_Description', N'Commission To CompNo', 'SCHEMA', N'dbo', 'TABLE', N'eSettleTranInstantDtlSum', 'COLUMN', N'wCC_ToSettleCompNo'
GO
EXEC sp_addextendedproperty N'MS_Description', N'For TransferCenter''s Guid', 'SCHEMA', N'dbo', 'TABLE', N'eSettleTranInstantDtlSum', 'COLUMN', N'wGuid'
GO

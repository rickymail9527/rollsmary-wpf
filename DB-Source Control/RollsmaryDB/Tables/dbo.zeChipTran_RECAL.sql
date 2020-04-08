CREATE TABLE [dbo].[zeChipTran_RECAL]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL CONSTRAINT [DF__eChipTran__wComp__12E4FC30] DEFAULT ((0)),
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eChipTran_RECAL__wCage__37D1C5B3] DEFAULT (''),
[wDate] [date] NOT NULL,
[wCurDateTime] [datetime2] NOT NULL CONSTRAINT [DF__eChipTran__wCurD__14CD44A2] DEFAULT ([dbo].[fnUTC8Now]()),
[wShift] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eChipTran__wShif__15C168DB] DEFAULT (''),
[wOrgDate] [datetime2] NOT NULL,
[wCounter] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eChipTran__wCoun__16B58D14] DEFAULT (''),
[wTranType] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eChipTran__wTran__17A9B14D] DEFAULT (''),
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eChipTran__wAgen__189DD586] DEFAULT (''),
[wDepositor] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eChipTran__wDepo__1991F9BF] DEFAULT (''),
[wRefNo] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wChipCode] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eChipTran__wChip__1A861DF8] DEFAULT (''),
[wCashChip] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eChipTran__wCash__1B7A4231] DEFAULT ((0)),
[wNNChip] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eChipTran__wNNCh__1C6E666A] DEFAULT ((0)),
[wCashChip_ToNew] [numeric] (18, 4) NULL CONSTRAINT [DF__eChipTran__wCash__1D628AA3] DEFAULT ((0)),
[wNNChip_ToNew] [numeric] (18, 4) NULL CONSTRAINT [DF__eChipTran__wNNCh__1E56AEDC] DEFAULT ((0)),
[wStoreType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eChipTran__wStor__1F4AD315] DEFAULT (''),
[wType] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eChipTran__wType__203EF74E] DEFAULT (''),
[wSysRemark] [nvarchar] (1500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wRemark] [nvarchar] (1500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eChipTran__wRema__21331B87] DEFAULT (''),
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wLastSettleDate] [date] NULL,
[wTotSetAmt_Cash] [numeric] (18, 4) NULL CONSTRAINT [DF__eChipTran__wTotS__22273FC0] DEFAULT ((0)),
[wTotSetAmt_NN] [numeric] (18, 4) NULL CONSTRAINT [DF__eChipTran__wTotS__231B63F9] DEFAULT ((0)),
[wPeriodCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wPrtPage] [int] NULL CONSTRAINT [DF__eChipTran__wPrtP__240F8832] DEFAULT ((0)),
[wPrtRow] [int] NULL CONSTRAINT [DF__eChipTran__wPrtR__2503AC6B] DEFAULT ((0)),
[wLinkRefNo] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wGuid] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wUpdBy] [bigint] NULL,
[wUpdDt] [datetime2] NULL CONSTRAINT [DF__eChipTran__wUpdD__25F7D0A4] DEFAULT ([dbo].[fnUTC8Now]()),
[wGrpTotAmt_Cash] [numeric] (18, 4) NULL CONSTRAINT [DF__eChipTran__wGrpT__26EBF4DD] DEFAULT ((0)),
[wIsInternal] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eChipTran__wIsIn__27E01916] DEFAULT ('N'),
[wIsInterest] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eChipTran__wIsIn__28D43D4F] DEFAULT ('N'),
[wInterestYearMth] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eChipTran__wInte__29C86188] DEFAULT (''),
[wAuthBy] [bigint] NULL,
[wIOURefNo] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eChipTran__wIOUR__2ABC85C1] DEFAULT (''),
[wGuidType] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCustomerRid] [bigint] NULL,
[wSettleInstantTranNo] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wFxRate] [numeric] (12, 6) NULL,
[wMonthlyRowID] [bigint] NULL,
[wToken] [varchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wIsTransfer] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eChipTran__wIsTr__2BB0A9FA] DEFAULT ('N'),
[wLocGrpTotAmt_Cash] [numeric] (18, 4) NULL,
[wTotAmt_Store] [numeric] (18, 6) NOT NULL CONSTRAINT [DF__eChipTran_RECAL__wTotA__220D6D1D] DEFAULT ((0)),
[wGrpTotAmt_Store] [numeric] (18, 6) NOT NULL CONSTRAINT [DF__eChipTran_RECAL__wGrpT__23019156] DEFAULT ((0)),
[wLocTotAmt_Store] [numeric] (18, 6) NOT NULL CONSTRAINT [DF__eChipTran_RECAL__wLocT__24E9D9C8] DEFAULT ((0)),
[wTotAmt_Win] [numeric] (18, 6) NOT NULL CONSTRAINT [DF__eChipTran_RECAL__wTotA__25DDFE01] DEFAULT ((0)),
[wGrpTotAmt_Win] [numeric] (18, 6) NOT NULL CONSTRAINT [DF__eChipTran_RECAL__wGrpT__26D2223A] DEFAULT ((0)),
[wLocTotAmt_Win] [numeric] (18, 6) NOT NULL CONSTRAINT [DF__eChipTran_RECAL__wLocT__27C64673] DEFAULT ((0)),
[wLineGrp] [nvarchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[zeChipTran_RECAL] ADD CONSTRAINT [PK__eChipTra__FFEE74505E1C82C0] PRIMARY KEY NONCLUSTERED  ([RowID]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_eChipTran02] ON [dbo].[zeChipTran_RECAL] ([wAgentCodeIn]) INCLUDE ([RowID]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_eChipTran05] ON [dbo].[zeChipTran_RECAL] ([wAgentCodeIn], [wSettleInstantTranNo]) INCLUDE ([wCashChip], [wCompNo]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE CLUSTERED INDEX [PI_eChipTran01_RECAL] ON [dbo].[zeChipTran_RECAL] ([wCompNo]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [eChipTran_RECAL_idx] ON [dbo].[zeChipTran_RECAL] ([wCompNo], [wCageCodeIn], [wType]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_eChipTran07] ON [dbo].[zeChipTran_RECAL] ([wCompNo], [wTranType], [wType], [wStatus]) INCLUDE ([wAgentCodeIn], [wCashChip], [wCurrCode], [wNNChip], [wTotSetAmt_Cash], [wTotSetAmt_NN]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_eChipTran04] ON [dbo].[zeChipTran_RECAL] ([wCurDateTime]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_eChipTran06] ON [dbo].[zeChipTran_RECAL] ([wDate]) INCLUDE ([wAgentCodeIn], [wCashChip], [wCompNo], [wCurDateTime], [wCustomerRid], [wNNChip], [wRemark], [wShift], [wTranType], [wType], [wUpdBy]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_eChipTran09] ON [dbo].[zeChipTran_RECAL] ([wGuid]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_eChipTran10] ON [dbo].[zeChipTran_RECAL] ([wRefNo]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_eChipTran08] ON [dbo].[zeChipTran_RECAL] ([wType], [wCompNo], [wCageCodeIn], [wCounter], [wCurrCode], [wStoreType], [wTranType]) INCLUDE ([wAgentCodeIn], [wCashChip]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO

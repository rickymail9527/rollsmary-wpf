CREATE TABLE [dbo].[eCustWinLossReading]
(
[RowID] [bigint] NOT NULL,
[wCustWinLossTranRID] [bigint] NOT NULL,
[wSeqNo] [int] NOT NULL CONSTRAINT [DF_eCustWinLossDtlReading_wSeqNo] DEFAULT ((0)),
[wCurDateTime] [datetime2] NOT NULL,
[wTableCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wBanker_NN] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eCustWinLossDtlReading_wBanker_NN] DEFAULT ((0)),
[wBanker_Cash] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eCustWinLossDtlReading_wBanker_Cash] DEFAULT ((0)),
[wPlayer_NN] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eCustWinLossDtlReading_wPlayer_NN] DEFAULT ((0)),
[wPlayer_Cash] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eCustWinLossDtlReading_wPlayer_Cash] DEFAULT ((0)),
[wBankerPair_NN] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eCustWinLossDtlReading_wBankerPair_NN] DEFAULT ((0)),
[wBankerPair_Cash] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eCustWinLossDtlReading_wBankerPair_Cash] DEFAULT ((0)),
[wPlayerPair_NN] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eCustWinLossDtlReading_wPlayerPair_NN] DEFAULT ((0)),
[wPlayerPair_Cash] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eCustWinLossDtlReading_wPlayerPair_Cash] DEFAULT ((0)),
[wTie_NN] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eCustWinLossDtlReading_wTie_NN] DEFAULT ((0)),
[wTie_Cash] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eCustWinLossDtlReading_wTie_Cash] DEFAULT ((0)),
[wIn_NN] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eCustWinLossDtlReading_wIn_NN] DEFAULT ((0)),
[wIn_Cash] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eCustWinLossDtlReading_wIn_Cash] DEFAULT ((0)),
[wOut_NN] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eCustWinLossDtlReading_wOut_NN] DEFAULT ((0)),
[wOut_Cash] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eCustWinLossDtlReading_wOut_Cash] DEFAULT ((0)),
[wTableAmt_NN] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eCustWinLossDtlReading_wTableAmt_NN] DEFAULT ((0)),
[wTableAmt_Cash] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eCustWinLossDtlReading_wTableAmt_Cash] DEFAULT ((0)),
[wWinLoss_NN] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eCustWinLossDtlReading_wWinLoss_NN] DEFAULT ((0)),
[wWinLoss_Cash] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eCustWinLossDtlReading_wWinLoss_Cash] DEFAULT ((0)),
[wRolling_NN] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eCustWinLossDtlReading_wRolling] DEFAULT ((0)),
[wRolling_Cash] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eCustWinLossReading_wRolling_Cash] DEFAULT ((0)),
[wAmtType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eCustWinLossReading_wAmtType] DEFAULT (''),
[wIsCapital] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eCustWinLossReading_wIsCapital] DEFAULT ('N'),
[wStatus] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eCustWinLossReading_wStatus] DEFAULT (''),
[wCustWinLossRemarkRID] [bigint] NULL,
[wCustWinLossRemarkVoidRID] [bigint] NULL,
[wFortuneNum] [int] NOT NULL CONSTRAINT [DF_eCustWinLossReading_wFortuneNum] DEFAULT ((0)),
[wUpdBy] [bigint] NOT NULL CONSTRAINT [DF_eCustWinLossDtlReading_wUpdBy] DEFAULT ((0)),
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF_eCustWinLossDtlReading_wUpdDt] DEFAULT ([dbo].[fnUTC8Now]())
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[eCustWinLossReading] ADD CONSTRAINT [PK_eCustWinLossReading] PRIMARY KEY NONCLUSTERED  ([RowID]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE UNIQUE CLUSTERED INDEX [PK__eCustWinLossDtlReading__20160919-102010] ON [dbo].[eCustWinLossReading] ([wCustWinLossTranRID], [wSeqNo]) ON [PRIMARY]
GO
EXEC sp_addextendedproperty N'MS_Description', N'庄 - 現金碼', 'SCHEMA', N'dbo', 'TABLE', N'eCustWinLossReading', 'COLUMN', N'wBanker_Cash'
GO
EXEC sp_addextendedproperty N'MS_Description', N'庄 - 泥碼', 'SCHEMA', N'dbo', 'TABLE', N'eCustWinLossReading', 'COLUMN', N'wBanker_NN'
GO
EXEC sp_addextendedproperty N'MS_Description', N'庄對 - 現金碼', 'SCHEMA', N'dbo', 'TABLE', N'eCustWinLossReading', 'COLUMN', N'wBankerPair_Cash'
GO
EXEC sp_addextendedproperty N'MS_Description', N'庄對 - 泥碼', 'SCHEMA', N'dbo', 'TABLE', N'eCustWinLossReading', 'COLUMN', N'wBankerPair_NN'
GO
EXEC sp_addextendedproperty N'MS_Description', N'日期', 'SCHEMA', N'dbo', 'TABLE', N'eCustWinLossReading', 'COLUMN', N'wCurDateTime'
GO
EXEC sp_addextendedproperty N'MS_Description', N'靴數', 'SCHEMA', N'dbo', 'TABLE', N'eCustWinLossReading', 'COLUMN', N'wFortuneNum'
GO
EXEC sp_addextendedproperty N'MS_Description', N'In - 現金碼', 'SCHEMA', N'dbo', 'TABLE', N'eCustWinLossReading', 'COLUMN', N'wIn_Cash'
GO
EXEC sp_addextendedproperty N'MS_Description', N'In - 泥碼', 'SCHEMA', N'dbo', 'TABLE', N'eCustWinLossReading', 'COLUMN', N'wIn_NN'
GO
EXEC sp_addextendedproperty N'MS_Description', N'加彩', 'SCHEMA', N'dbo', 'TABLE', N'eCustWinLossReading', 'COLUMN', N'wIsCapital'
GO
EXEC sp_addextendedproperty N'MS_Description', N'Out - 現金碼', 'SCHEMA', N'dbo', 'TABLE', N'eCustWinLossReading', 'COLUMN', N'wOut_Cash'
GO
EXEC sp_addextendedproperty N'MS_Description', N'Out - 泥碼', 'SCHEMA', N'dbo', 'TABLE', N'eCustWinLossReading', 'COLUMN', N'wOut_NN'
GO
EXEC sp_addextendedproperty N'MS_Description', N'閒 - 現金碼', 'SCHEMA', N'dbo', 'TABLE', N'eCustWinLossReading', 'COLUMN', N'wPlayer_Cash'
GO
EXEC sp_addextendedproperty N'MS_Description', N'閒 - 泥碼', 'SCHEMA', N'dbo', 'TABLE', N'eCustWinLossReading', 'COLUMN', N'wPlayer_NN'
GO
EXEC sp_addextendedproperty N'MS_Description', N'閒對 - 現金碼', 'SCHEMA', N'dbo', 'TABLE', N'eCustWinLossReading', 'COLUMN', N'wPlayerPair_Cash'
GO
EXEC sp_addextendedproperty N'MS_Description', N'閒對 - 泥碼', 'SCHEMA', N'dbo', 'TABLE', N'eCustWinLossReading', 'COLUMN', N'wPlayerPair_NN'
GO
EXEC sp_addextendedproperty N'MS_Description', N'轉碼數 - 現金碼', 'SCHEMA', N'dbo', 'TABLE', N'eCustWinLossReading', 'COLUMN', N'wRolling_Cash'
GO
EXEC sp_addextendedproperty N'MS_Description', N'轉碼數 - 泥碼', 'SCHEMA', N'dbo', 'TABLE', N'eCustWinLossReading', 'COLUMN', N'wRolling_NN'
GO
EXEC sp_addextendedproperty N'MS_Description', N'局號', 'SCHEMA', N'dbo', 'TABLE', N'eCustWinLossReading', 'COLUMN', N'wSeqNo'
GO
EXEC sp_addextendedproperty N'MS_Description', N'枱面數 - 現金碼', 'SCHEMA', N'dbo', 'TABLE', N'eCustWinLossReading', 'COLUMN', N'wTableAmt_Cash'
GO
EXEC sp_addextendedproperty N'MS_Description', N'枱面數 - 泥碼', 'SCHEMA', N'dbo', 'TABLE', N'eCustWinLossReading', 'COLUMN', N'wTableAmt_NN'
GO
EXEC sp_addextendedproperty N'MS_Description', N'枱號', 'SCHEMA', N'dbo', 'TABLE', N'eCustWinLossReading', 'COLUMN', N'wTableCodeIn'
GO
EXEC sp_addextendedproperty N'MS_Description', N'和 - 現金碼', 'SCHEMA', N'dbo', 'TABLE', N'eCustWinLossReading', 'COLUMN', N'wTie_Cash'
GO
EXEC sp_addextendedproperty N'MS_Description', N'和 - 泥碼', 'SCHEMA', N'dbo', 'TABLE', N'eCustWinLossReading', 'COLUMN', N'wTie_NN'
GO
EXEC sp_addextendedproperty N'MS_Description', N'上下數 - 現金碼', 'SCHEMA', N'dbo', 'TABLE', N'eCustWinLossReading', 'COLUMN', N'wWinLoss_Cash'
GO
EXEC sp_addextendedproperty N'MS_Description', N'上下數 - 泥碼', 'SCHEMA', N'dbo', 'TABLE', N'eCustWinLossReading', 'COLUMN', N'wWinLoss_NN'
GO

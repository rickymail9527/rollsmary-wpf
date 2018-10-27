CREATE TABLE [telb].[eTelebetAgentWalletTran]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL CONSTRAINT [DF_eTelebetAgentWalletTran_wCompNo] DEFAULT ((0)),
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eTelebetAgentWalletTran_wCageCodeIn] DEFAULT (''),
[wDate] [date] NOT NULL,
[wShift] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eTelebetAgentWalletTran_wShift] DEFAULT ('4'),
[wCurDateTime] [datetime2] NOT NULL CONSTRAINT [DF_eTelebetAgentWalletTran_wCurDateTime] DEFAULT ([dbo].[fnUTC8Now]()),
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eTelebetAgentWalletTran_wAgentCodeIn] DEFAULT (''),
[wTranType] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eTelebetAgentWalletTran_wTranType] DEFAULT (''),
[wActionType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eTelebetAgentWalletTran_wActionType] DEFAULT (''),
[wType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eTelebetAgentWalletTran_wType] DEFAULT (''),
[wCapitalType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eTelebetAgentWalletTran_wCapitalType] DEFAULT (''),
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eTelebetAgentWalletTran_wCurrCode] DEFAULT (''),
[wRatio] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eTelebetAgentWalletTran_wRatio] DEFAULT ((-1)),
[wAmount] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eTelebetAgentWalletTran_wAmount] DEFAULT ((0)),
[wAmount_C] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eTelebetAgentWalletTran_wAmount_C] DEFAULT ((0)),
[wAmount_S] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eTelebetAgentWalletTran_wAmount_S] DEFAULT ((0)),
[wAmount_I] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eTelebetAgentWalletTran_wAmount_I] DEFAULT ((0)),
[wAmount_CI] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eTelebetAgentWalletTran_wAmount_CI] DEFAULT ((0)),
[wAmount_MI] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eTelebetAgentWalletTran_wAmount_MI] DEFAULT ((0)),
[wStatus] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eTelebetA__wStat__2CCFB6BC] DEFAULT (''),
[wRemark] [nvarchar] (1500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eTelebetAgentWalletTran_wRemark] DEFAULT (N''),
[wGuid] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eTelebetAgentWalletTran_wGuid] DEFAULT (''),
[wChipGuid] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_Table_1_wIOUGuid1] DEFAULT (''),
[wIOUGuid] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eTelebetAgentWalletTran_wIOUGuid] DEFAULT (''),
[wUpdBy] [bigint] NOT NULL CONSTRAINT [DF_eTelebetAgentWalletTran_wUpdBy] DEFAULT ((0)),
[wAuthBy] [bigint] NOT NULL CONSTRAINT [DF_eTelebetAgentWalletTran_wAuthBy] DEFAULT ((0)),
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF_eTelebetAgentWalletTran_wUpdDt] DEFAULT ([dbo].[fnUTC8Now]())
) ON [OLTP_DFG]
GO
ALTER TABLE [telb].[eTelebetAgentWalletTran] ADD CONSTRAINT [PK_eTelebetAgentWalletTran] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

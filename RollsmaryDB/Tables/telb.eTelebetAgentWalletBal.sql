CREATE TABLE [telb].[eTelebetAgentWalletBal]
(
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eTelebetAgentWalletBal_wAgentCodeIn] DEFAULT (''),
[wCompNo] [int] NOT NULL,
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eTelebetAgentWalletBal_wCageCodeIn] DEFAULT (''),
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eTelebetAgentWalletBal_wCurrCode] DEFAULT (N'HKD'),
[wRatio] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eTelebetAgentWalletBal_wRatio] DEFAULT ((-1)),
[wActionType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eTelebetAgentWalletBal_wActionType] DEFAULT (''),
[wType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAmount] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eTelebetAgentWalletBal_wAmount] DEFAULT ((0)),
[wAmount_C] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eTelebetAgentWalletBal_wAmount_C] DEFAULT ((0)),
[wAmount_S] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eTelebetAgentWalletBal_wAmount_S] DEFAULT ((0)),
[wAmount_I] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eTelebetAgentWalletBal_wAmount_I] DEFAULT ((0)),
[wAmount_CI] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eTelebetAgentWalletBal_wAmount_CI] DEFAULT ((0)),
[wAmount_MI] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eTelebetAgentWalletBal_wAmount_MI] DEFAULT ((0))
) ON [OLTP_DFG]
GO
ALTER TABLE [telb].[eTelebetAgentWalletBal] ADD CONSTRAINT [PK_eTelebetAgentWalletBal_1] PRIMARY KEY CLUSTERED  ([wAgentCodeIn], [wCompNo], [wCageCodeIn], [wCurrCode], [wRatio], [wActionType], [wType]) ON [OLTP_DFG]
GO

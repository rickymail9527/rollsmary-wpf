CREATE TABLE [dbo].[eSettleTranBPointPay_TryRun]
(
[RowID] [bigint] NOT NULL,
[wCurDateTime] [datetime2] NOT NULL,
[wYearMth] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eSettleTranBPointPay_TryRun_wYearMth] DEFAULT (''),
[wFromAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eSettleTranBPointPay_TryRun_wFromAgentCodeIn] DEFAULT (''),
[wToAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eSettleTranBPointPay_TryRun_wToAgentCodeIn] DEFAULT (''),
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eSettleTranBPointPay_TryRun_wCurrCode] DEFAULT (''),
[wAmount] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eSettleTranBPointPay_TryRun_wAmount] DEFAULT ((0)),
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eSettleTranBPointPay_TryRun_wStatus] DEFAULT ('O'),
[wIsVoid] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eSettleTranBPointPay_TryRun_wIsVoid] DEFAULT ('N'),
[wGuid] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eSettleTranBPointPay_TryRun_wGuid] DEFAULT (''),
[wSettleTranNo] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eSettleTranBPointPay_TryRun_wRefNo] DEFAULT (''),
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eSettleTranBPointPay_TryRun] ADD CONSTRAINT [PK_eSettleTranBPointPay_TryRun] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

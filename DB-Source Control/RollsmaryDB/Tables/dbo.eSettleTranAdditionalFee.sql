CREATE TABLE [dbo].[eSettleTranAdditionalFee]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wYearMth] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eSettleTranAdditionalFee_wYearMth] DEFAULT (''),
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eSettleTranAdditionalFee_wAgentCodeIn] DEFAULT (''),
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eSettleTranAdditionalFee_wCurrCode] DEFAULT (''),
[wAmount] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eSettleTranAdditionalFee_wAmount] DEFAULT ((0)),
[wTotSetAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eSettleTranAdditionalFee_wTotSetAmt] DEFAULT ((0)),
[wUpdBy] [bigint] NOT NULL CONSTRAINT [DF_eSettleTranAdditionalFee_wUpdBy] DEFAULT ((0)),
[wUpdDt] [datetime2] NOT NULL
)
GO
ALTER TABLE [dbo].[eSettleTranAdditionalFee] ADD CONSTRAINT [PK_eSettleTranAdditionalFee] PRIMARY KEY CLUSTERED  ([RowID])
GO

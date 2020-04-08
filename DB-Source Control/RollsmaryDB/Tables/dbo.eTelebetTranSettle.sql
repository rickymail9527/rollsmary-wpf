CREATE TABLE [dbo].[eTelebetTranSettle]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wCompNo] [int] NOT NULL CONSTRAINT [DF_eTelebetTranSettle_wCompNo] DEFAULT ((0)),
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eTelebetTranSettle_wCageCodeIn] DEFAULT (''),
[wCurDateTime] [datetime2] NOT NULL,
[wType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eTelebetTranSettle_wType] DEFAULT (''),
[wSessionID] [bigint] NOT NULL CONSTRAINT [DF_eTelebetTranSettle_wSessionID] DEFAULT ((0)),
[wYearMth] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eTelebetTranSettle_wYearMth] DEFAULT (''),
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eTelebetTranSettle_wAgentCodeIn] DEFAULT (''),
[wSettleCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eTelebetTranSettle_wSettleCurrCode] DEFAULT (''),
[wRollTypeCode] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eTelebetTranSettle_wRollTypeCode] DEFAULT (''),
[wRollingAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eTelebetTranSettle_wRollingAmt] DEFAULT ((0)),
[wCommRate] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eTelebetTranSettle_wCommRate] DEFAULT ((0)),
[wDrinkRate] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eTelebetTranSettle_wDrinkRate] DEFAULT ((0)),
[wSettleCommission] [numeric] (18, 4) NOT NULL,
[wSettleDrink] [numeric] (18, 4) NOT NULL,
[wSettleInstantTranNo] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eTelebetTranSettle_wSettleInstantTranNo] DEFAULT ('')
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eTelebetTranSettle] ADD CONSTRAINT [PK_eTelebetTranSettle] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO

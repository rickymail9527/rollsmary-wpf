CREATE TABLE [dbo].[eAgentCommDrinkDtl]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wCompNo] [int] NOT NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wDnAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wYearMth] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRollTypeCode] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wTableType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wPlayType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wChipCode] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCurr] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCustType] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCurrCodeLocal] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wFxRateCurrToLocal] [numeric] (12, 6) NULL,
[wFxRateDivideCurrToLocal] [numeric] (12, 6) NULL,
[wCommRate] [numeric] (18, 6) NULL,
[wDrinkRate] [numeric] (18, 6) NULL,
[wRollingOrg] [numeric] (22, 4) NULL,
[wCommOrg] [numeric] (18, 4) NULL,
[wDrinkShareOrg] [numeric] (18, 4) NULL,
[wDrinkNonShareOrg] [numeric] (18, 4) NULL,
[wRolling] [numeric] (22, 4) NULL,
[wComm] [numeric] (18, 4) NULL,
[wDrinkShare] [numeric] (18, 4) NULL,
[wDrinkNonShare] [numeric] (18, 4) NULL,
[wDrinkGrp] [int] NULL,
[wIsBonus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wBonusType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCondition] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wRollTranNo] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wSettleCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wFxRateCurrToHKD] [numeric] (12, 6) NULL,
[wFxRateDivideCurrToHKD] [numeric] (12, 6) NULL,
[wCommDeductPriority] [smallint] NULL,
[wIsLocalCapital] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wShowType] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wIsTelbRolling] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAgentCommDrinkDtl_wIsSCGunner1] DEFAULT ('N'),
[wIsSCGunner] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAgentCommDrinkDtl_wIsSCGunner] DEFAULT ('N'),
[wPointSettleType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAgentCommDrinkDtl_wPointSettleType] DEFAULT (''),
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAgentCommDrinkDtl_wCageCodeIn] DEFAULT (''),
[wCommSettleCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF_eAgentCommDrinkDtl_wCommSettleCurrCode] DEFAULT (''),
[wCommSettle] [numeric] (18, 4) NULL CONSTRAINT [DF_eAgentCommDrinkDtl_wCommSettle] DEFAULT ((0))
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[eAgentCommDrinkDtl] ADD CONSTRAINT [eAgentCommDrinkDtl_pk] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [PI_eAgentCommDrinkDtl01] ON [dbo].[eAgentCommDrinkDtl] ([wAgentCodeIn], [wYearMth]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO

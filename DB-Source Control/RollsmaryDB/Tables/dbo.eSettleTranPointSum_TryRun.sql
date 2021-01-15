CREATE TABLE [dbo].[eSettleTranPointSum_TryRun]
(
[RowID] [bigint] NOT NULL,
[wType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRecordRid] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wSettleLineGrp] [nvarchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wSettleYearMth] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wYearMth] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wExpirePeriod] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wFxRateLocalToHKD_Point_OrgTran] [numeric] (12, 6) NULL CONSTRAINT [DF__eSettleTr__wFxRa__047DD58D] DEFAULT ((0)),
[wFxRateLocalToHKD_Point] [numeric] (12, 6) NULL,
[wDrinkMix_Org] [numeric] (18, 4) NULL,
[wDrinkShare_Org] [numeric] (18, 4) NULL,
[wDrinkNonShare_Org] [numeric] (18, 4) NULL,
[wDrinkMix] [numeric] (18, 4) NULL,
[wDrinkShare] [numeric] (18, 4) NULL,
[wDrinkNonShare] [numeric] (18, 4) NULL,
[wDrinkMixSettle] [numeric] (18, 4) NULL,
[wDrinkShareSettle] [numeric] (18, 4) NULL,
[wDrinkNonShareSettle] [numeric] (18, 4) NULL,
[wDrinkShareToCash_Point] [numeric] (18, 4) NULL,
[wDrinkShareToCash] [numeric] (18, 4) NULL,
[wDrinkShareToCashSettle] [numeric] (18, 4) NULL,
[wDrinkNonShareToCash_Point] [numeric] (18, 4) NULL,
[wDrinkNonShareToCash] [numeric] (18, 4) NULL,
[wDrinkToCashRate] [numeric] (18, 4) NULL,
[wDrinkGrp] [int] NULL,
[wSettleRID] [bigint] NULL,
[wIsDrinkToCash] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wAllowToDeductCardExp] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wDrinkCurr] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wLocationGrp] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eSettleTranPointSum_TryRun] ADD CONSTRAINT [PK_eSettleTranPointSum_TryRun] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
GRANT DELETE ON  [dbo].[eSettleTranPointSum_TryRun] TO [acssupport]
GO
GRANT INSERT ON  [dbo].[eSettleTranPointSum_TryRun] TO [acssupport]
GO
GRANT SELECT ON  [dbo].[eSettleTranPointSum_TryRun] TO [acssupport]
GO

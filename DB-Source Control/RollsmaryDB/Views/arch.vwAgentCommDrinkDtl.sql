SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO









CREATE VIEW [arch].[vwAgentCommDrinkDtl]
AS
SELECT
    eacdd.RowID,
    eacdd.wCompNo,
    eacdd.wAgentCodeIn,
    eacdd.wDnAgentCodeIn,
    eacdd.wYearMth,
    eacdd.wRollTypeCode,
    eacdd.wTableType,
    eacdd.wPlayType,
    eacdd.wChipCode,
    eacdd.wCurr,
    eacdd.wCustType,
    eacdd.wCurrCodeLocal,
    eacdd.wFxRateCurrToLocal,
    eacdd.wFxRateDivideCurrToLocal,
    eacdd.wCommRate,
    eacdd.wDrinkRate,
    eacdd.wRollingOrg,
    eacdd.wCommOrg,
    eacdd.wDrinkShareOrg,
    eacdd.wDrinkNonShareOrg,
    eacdd.wRolling,
    eacdd.wComm,
    eacdd.wDrinkShare,
    eacdd.wDrinkNonShare,
    eacdd.wDrinkGrp,
    eacdd.wIsBonus,
    eacdd.wBonusType,
    eacdd.wCondition,
    eacdd.wRollTranNo,
    eacdd.wSettleCurrCode,
    eacdd.wFxRateCurrToHKD,
    eacdd.wFxRateDivideCurrToHKD,
    eacdd.wCommDeductPriority,
    eacdd.wIsLocalCapital,
    eacdd.wShowType,
    eacdd.wIsTelbRolling,
    eacdd.wIsSCGunner,
    eacdd.wPointSettleType,
    eacdd.wCageCodeIn,
	eacdd.wCommSettleCurrCode,
	eacdd.wCommSettle
FROM [RollsMary].[dbo].eAgentCommDrinkDtl AS eacdd
WHERE 1 = 0;









GO

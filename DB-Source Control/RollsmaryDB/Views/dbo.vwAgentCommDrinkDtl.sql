SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE VIEW [dbo].[vwAgentCommDrinkDtl]
AS
SELECT   eacdd.RowID, eacdd.wCompNo, mc.wCName AS wCompCName, eacdd.wAgentCodeIn, eacdd.wDnAgentCodeIn, 
                ma.wAgentCode, ma.wCName AS wDnAgentCName, eacdd.wYearMth, eacdd.wRollTypeCode, 
                mrt.wCName AS wRollTypeCName, eacdd.wTableType, eacdd.wPlayType, eacdd.wChipCode, eacdd.wCurr, 
                eacdd.wCustType, eacdd.wCurrCodeLocal, eacdd.wFxRateCurrToLocal, eacdd.wFxRateDivideCurrToLocal, 
                eacdd.wCommRate, eacdd.wDrinkRate, eacdd.wRollingOrg, eacdd.wCommOrg, eacdd.wDrinkShareOrg, 
                eacdd.wDrinkNonShareOrg, eacdd.wRolling, eacdd.wComm, eacdd.wDrinkShare, eacdd.wDrinkNonShare, 
                eacdd.wDrinkGrp, eacdd.wIsBonus, eacdd.wBonusType, eacdd.wCondition, eacdd.wRollTranNo, eacdd.wSettleCurrCode, 
                eacdd.wFxRateCurrToHKD, eacdd.wFxRateDivideCurrToHKD, eacdd.wCommDeductPriority, 
                mlu.wTitle AS wIsLocalCapital, eacdd.wShowType, mc.wLocation, mcg.wCName AS wCageCName
FROM      dbo.eAgentCommDrinkDtl AS eacdd LEFT OUTER JOIN
                dbo.mAgent AS ma ON ma.wAgentCodeIn = eacdd.wDnAgentCodeIn LEFT OUTER JOIN
                dbo.mCompany AS mc ON mc.wCompNo = eacdd.wCompNo LEFT OUTER JOIN
                dbo.mRollType AS mrt ON eacdd.wRollTypeCode = mrt.wRollTypeCode AND mrt.wCompNo = 10 LEFT OUTER JOIN
                dbo.mLookUp AS mlu ON mlu.wCode = eacdd.wIsLocalCapital AND mlu.wType = 'ACCT_YES_NO' LEFT OUTER JOIN
                dbo.mCage AS mcg ON mcg.wCageCodeIn = eacdd.wCageCodeIn
GO

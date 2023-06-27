SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE VIEW [dbo].[vwRollTranDtl]
AS
SELECT
	rtd.RowID, rtd.wCompNo, rtd.wCageCodeIn, rtd.wTranNo, rtd.wSeqNo, 
    rtd.wDate, rtd.wShift, rtd.wPeriodCodeIn, rtd.wRollDateTime, rtd.wCashType, 
    rtd.wRolling, rtd.wDailyBal, rtd.wMthBal, rtd.wRemark, rtd.wSetType, 
    rtd.wUpdBy, rtd.wUpdDt, rtd.wPrtPage, rtd.wPrtRow, wRollTranRolling = rtd.wRollTranBal, 
    rtd.wIOURefNo, rtd.wSettleInstantTranNo, rtd.wYear, rtd.wMonth, rtd.wAgentCodeIn, 
    rtd.wCageDailyBal, rtd.wCageMthBal, rtd.wCurrCode, rtd.wFxRate, wIsMthInterestRoll = ISNULL(rtd.wIsMthInterestRoll, 'N'), 
    wIsLocalCapital = ISNULL(rtd.wIsLocalCapital, 'N'), ISNULL(rt.wCustType, 'N') AS wCustType, rt.wPlayType AS wPlayType, rtd.wAuthBy, rtd.wFxRateChip, rtd.wRollingHKD,
    
	rt.wCounter, rt.wAgentStaffName, rt.wIsGrpFirst, rt.wIsCageFirst, rt.wInDateTime, 
    rt.wOutDateTime, rt.wCustWinLoss, rt.wRefNoOperate, rt.wRefNoForeign, rt.wRefNoBPlay,
	rt.wChipCode, rt.wCardCode,
	rtd.wTelbSessionID, rt.wShowType,
	a.wAgentCode, a.wAgentCode_Old, a.wAgentCode_Src, a.wCName, a.wAgentCode_Display, 
    a.wLineGrp, a.wSort1, a.wSort2, a.wSort3, 

    wCageCName = c.wCName, 

	rtdrCAS.wRollInput AS wCashAmt, rtdrCAP.wRollInput AS wCapitalAmt, rtdrIOU.wRollInput AS wIOUAmt, rtdrCIO.wRollInput AS wCIOUAmt, 
	rtdrCAS.wRollRatio AS wCashRatioAmt, rtdrCAP.wRollRatio AS wCapitalRatioAmt, rtdrIOU.wRollRatio AS wIOURatioAmt, rtdrCIO.wRollRatio AS wCIOURatioAmt,
	rtdrCAS.wRatio AS wCashRatio, rtdrCAP.wRatio AS wCapitalRatio, rtdrIOU.wRatio AS wIOURatio, rtdrCIO.wRatio AS wCIOURatio, u.wCName AS wUpdCName
FROM     dbo.eRollTranDtl  AS rtd  LEFT OUTER JOIN 
						-- dbo.eRollTranDtlIOU ertdi  ON ertdi.wReferRID= rtd.RowID LEFT OUTER JOIN
                         dbo.mCage AS c ON rtd.wCageCodeIn = c.wCageCodeIn LEFT OUTER JOIN
                         dbo.eRollTran AS rt ON rtd.wTranNo = rt.wTranNo LEFT OUTER JOIN
                         dbo.eRollTranDtlRatio AS rtdrCAS ON rtdrCAS.wReferRID = rtd.RowID AND rtdrCAS.wRollTypeCode = 'C' LEFT OUTER JOIN
                         dbo.eRollTranDtlRatio AS rtdrCAP ON rtdrCAP.wReferRID = rtd.RowID AND rtdrCAP.wRollTypeCode = 'S' LEFT OUTER JOIN
                         dbo.eRollTranDtlRatio AS rtdrIOU ON rtdrIOU.wReferRID = rtd.RowID AND rtdrIOU.wRollTypeCode = 'I' LEFT OUTER JOIN
                         dbo.eRollTranDtlRatio AS rtdrCIO ON rtdrCIO.wReferRID = rtd.RowID AND rtdrCIO.wRollTypeCode = 'CI' LEFT OUTER JOIN
                         dbo.eRollTranDtlRatio AS rtdrMI ON rtdrCIO.wReferRID = rtd.RowID AND rtdrCIO.wRollTypeCode = 'MI' LEFT OUTER JOIN
                         dbo.mAgent AS a ON rt.wAgentCodeIn = a.wAgentCodeIn AND a.wStatus = 'A' LEFT OUTER JOIN
                         dbo.mUsr AS u WITH (NOLOCK) ON u.RowID = rtd.wUpdBy



GO

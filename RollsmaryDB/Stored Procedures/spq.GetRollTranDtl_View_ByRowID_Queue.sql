SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRollTranDtl_View_ByRowID_Queue]
(
	/*Get 所有Field，vwRollTranDtl
		For sync to Cali*/
	@pRowID bigint
)
AS
BEGIN
	SET NOCOUNT ON;
	/*舊代碼vwRollTranDtl _rollTranDtl = pDb.vwRollTranDtl.Where(c => c.RowID == _apiLog.wReferRID).FirstOrDefault();
     */
	 ;With cteAllRollTran AS
	(
		Select RowID, wCounter, wAgentStaffName, wIsGrpFirst, wIsCageFirst, wInDateTime, wTelbSessionID, wCustType, wPlayType,
		wOutDateTime, wCustWinLoss, wRefNoOperate, wRefNoForeign, wRefNoBPlay, wChipCode, wCardCode, wTranNo, wAgentCodeIn
		from arch.vwRollTran WITH (nolock)
		UNION ALL
		Select RowID, wCounter, wAgentStaffName, wIsGrpFirst, wIsCageFirst, wInDateTime, wTelbSessionID, wCustType, wPlayType,
		wOutDateTime, wCustWinLoss, wRefNoOperate, wRefNoForeign, wRefNoBPlay, wChipCode, wCardCode, wTranNo, wAgentCodeIn 
		from dbo.eRollTran WITH (nolock)
	), cteAllRollTranDtl AS
	(
		Select RowID, wCompNo, wCageCodeIn, wTranNo, wSeqNo, wDate, wShift, wPeriodCodeIn, wRollDateTime, wCashType, wRolling, 
		wDailyBal, wMthBal, wRemark, wSetType, wUpdBy, wUpdDt, wPrtPage, wPrtRow, wRollTranBal, wIOURefNo, wSettleInstantTranNo, 
		wYear, wMonth, wAgentCodeIn, wCageDailyBal, wCageMthBal, wCurrCode, wFxRate, wIsMthInterestRoll, wIsLocalCapital,
		wAuthBy, wFxRateChip, wRollingHKD
		from arch.vwRollTranDtl WITH (nolock)
		UNION ALL
		Select RowID, wCompNo, wCageCodeIn, wTranNo, wSeqNo, wDate, wShift, wPeriodCodeIn, wRollDateTime, wCashType, wRolling, 
		wDailyBal, wMthBal, wRemark, wSetType, wUpdBy, wUpdDt, wPrtPage, wPrtRow, wRollTranBal, wIOURefNo, wSettleInstantTranNo, 
		wYear, wMonth, wAgentCodeIn, wCageDailyBal, wCageMthBal, wCurrCode, wFxRate, wIsMthInterestRoll, wIsLocalCapital,
		wAuthBy, wFxRateChip, wRollingHKD 
		from dbo.eRollTranDtl WITH (nolock)

	), 
	  cteAllRollTranDtlWithIOURefNo AS
	(
	  Select rtd.RowID, rtd.wCompNo, rtd.wCageCodeIn, rtd.wTranNo, rtd.wSeqNo, rtd.wDate, rtd.wShift, rtd.wPeriodCodeIn, rtd.wRollDateTime, rtd.wCashType, rtd.wRolling, 
		rtd.wDailyBal, rtd.wMthBal, rtd.wRemark, rtd.wSetType, rtd.wUpdBy, rtd.wUpdDt, rtd.wPrtPage, rtd.wPrtRow, rtd.wRollTranBal, rtdi.wIOURefNo, rtd.wSettleInstantTranNo, 
		rtd.wYear, rtd.wMonth, rtd.wAgentCodeIn, rtd.wCageDailyBal, rtd.wCageMthBal, rtd.wCurrCode, rtd.wFxRate, rtd.wIsMthInterestRoll, rtd.wIsLocalCapital,
		rtd.wAuthBy, rtd.wFxRateChip, rtd.wRollingHKD 
		from cteAllRollTranDtl rtd WITH (nolock)
		Left JOIN eRollTranDtlIOU rtdi ON rtd.RowID = rtdi.wReferRID
	),
	   cteAllRollTranDtlWithIOURefNoV2 AS
	(
	    Select DISTINCT rtd.RowID, rtd.wCompNo, rtd.wCageCodeIn, rtd.wTranNo, rtd.wSeqNo, rtd.wDate, rtd.wShift, rtd.wPeriodCodeIn, rtd.wRollDateTime, rtd.wCashType, rtd.wRolling, 
		rtd.wDailyBal, rtd.wMthBal, rtd.wRemark, rtd.wSetType, rtd.wUpdBy, rtd.wUpdDt, rtd.wPrtPage, rtd.wPrtRow, rtd.wRollTranBal, 
		wIOURefNo=STUFF((SELECT ',' +  wIOURefNo
                          FROM cteAllRollTranDtlWithIOURefNo AS rtd2 WHERE rtd2.RowID = rtd.RowID
                          FOR XML PATH('')), 1, 1, ''),
		rtd.wSettleInstantTranNo, rtd.wYear, rtd.wMonth, rtd.wAgentCodeIn, rtd.wCageDailyBal, rtd.wCageMthBal, rtd.wCurrCode, rtd.wFxRate, rtd.wIsMthInterestRoll, rtd.wIsLocalCapital,
		rtd.wAuthBy, rtd.wFxRateChip, rtd.wRollingHKD
		FROM cteAllRollTranDtlWithIOURefNo AS rtd
	),	
	   cteAllRollTranDtlRatio AS (
		SELECT wRollTypeCode, wReferRID, wRollRatio, wRollInput, wRatio FROM dbo.eRollTranDtlRatio AS ertdr
		UNION ALL
		SELECT wRollTypeCode, wReferRID, wRollRatio, wRollInput, wRatio FROM arch.vwRollTranDtlRatio AS vrtdr
	), cteRollTranDtl AS(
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
			rt.wTelbSessionID,
			a.wAgentCode, a.wAgentCode_Old, a.wAgentCode_Src, a.wCName, a.wAgentCode_Display, 
			a.wLineGrp, a.wSort1, a.wSort2, a.wSort3, 
			wCageCName = c.wCName, 
			rtdrCAS.wRollInput AS wCashAmt, rtdrCAP.wRollInput AS wCapitalAmt, rtdrIOU.wRollInput AS wIOUAmt, rtdrCIO.wRollInput AS wCIOUAmt, rtdrMIO.wRollInput,
			rtdrCAS.wRollRatio AS wCashRatioAmt, rtdrCAP.wRollRatio AS wCapitalRatioAmt, rtdrIOU.wRollRatio AS wIOURatioAmt, rtdrCIO.wRollRatio AS wCIOURatioAmt,rtdrMIO.wRollRatio AS wMIORatioAmt, 
			rtdrCAS.wRatio AS wCashRatio, rtdrCAP.wRatio AS wCapitalRatio, rtdrIOU.wRatio AS wIOURatio, rtdrCIO.wRatio AS wCIOURatio, rtdrMIO.wRatio AS wMIORatio,
			 u.wCName AS wUpdCName
		FROM  cteAllRollTranDtlWithIOURefNoV2 AS rtd WITH (NOLOCK) LEFT OUTER JOIN
				dbo.mCage AS c ON rtd.wCageCodeIn = c.wCageCodeIn LEFT OUTER JOIN
				cteAllRollTran AS rt WITH (NOLOCK) ON rtd.wTranNo = rt.wTranNo LEFT OUTER JOIN
				cteAllRollTranDtlRatio AS rtdrCAS ON rtdrCAS.wReferRID = rtd.RowID AND rtdrCAS.wRollTypeCode = 'C' LEFT OUTER JOIN
				cteAllRollTranDtlRatio AS rtdrCAP ON rtdrCAP.wReferRID = rtd.RowID AND rtdrCAP.wRollTypeCode = 'S' LEFT OUTER JOIN
				cteAllRollTranDtlRatio AS rtdrIOU ON rtdrIOU.wReferRID = rtd.RowID AND rtdrIOU.wRollTypeCode = 'I' LEFT OUTER JOIN
				cteAllRollTranDtlRatio AS rtdrCIO ON rtdrCIO.wReferRID = rtd.RowID AND rtdrCIO.wRollTypeCode = 'CI' LEFT OUTER JOIN
				cteAllRollTranDtlRatio AS rtdrMIO ON rtdrMIO.wReferRID = rtd.RowID AND rtdrMIO.wRollTypeCode = 'MI' LEFT OUTER JOIN
				dbo.mAgent AS a ON rt.wAgentCodeIn = a.wAgentCodeIn AND a.wStatus = 'A' LEFT OUTER JOIN
				dbo.mUsr AS u WITH (NOLOCK) ON u.RowID = rtd.wUpdBy

	 )
	 SELECT * 
		FROM cteRollTranDtl
		WHERE RowID = @pRowID;
END
GO

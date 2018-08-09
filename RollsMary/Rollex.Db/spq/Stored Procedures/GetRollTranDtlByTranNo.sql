/*
	exec spq.GetRollTranDtlByTranNo '1000280348'
	exec [spqGetCounterRollingRollTran] 10 ,'', '-1'
*/
CREATE PROCEDURE [spq].[GetRollTranDtlByTranNo]
(
	/*版面:賬房轉碼*/
	@pTranNo varchar(14) -- get outstanding when = -1, otherwise get by tranNo
)
AS
BEGIN
	SET NOCOUNT ON;

	SELECT rtd.RowID, rtd.wCompNo, rtd.wCageCodeIn, rtd.wTranNo, rtd.wSeqNo, 
		 rtd.wDate, rtd.wShift, rtd.wRollDateTime, rtd.wCashType, 
		 rtd.wRolling, rtd.wDailyBal, rtd.wMthBal, rtd.wRemark, rtd.wSetType,rtd.wUpdBy, rtd.wUpdDt, rtd.wPrtPage, rtd.wPrtRow,
		  rtd.wYear, rtd.wMonth, rtd.wIOURefNo, rt.wCardCode, rtd.wPeriodCodeIn, rtd.wCurrCode, rt.wCounter, rt.wAgentStaffName,
		   rtd.wRollTranBal AS wRollTranRolling, rtd.wAgentCodeIn, a.wAgentCode, rt.wInDateTime, rt.wOutDateTime
		  ,a.wAgentCode_Old, a.wAgentCode_Src, a.wCName, a.wAgentCode_Display, a.wLineGrp, a.wSort1, a.wSort2, a.wSort3, c.wCName AS wCageCName

		  , rtdrCAS.wRollInput AS wCashAmt
		  , rtdrCAP.wRollInput AS wCapitalAmt
		  , rtdrIOU.wRollInput AS wIOUAmt
		  , rtdrCIO.wRollInput AS wCIOUAmt
		  , ISNULL(rtdrMIO.wRollInput,0) AS wMIOUAmt

		  , rtdrCAS.wRollRatio AS wCashRatioAmt
		  , rtdrCAP.wRollRatio AS wCapitalRatioAmt
		  , rtdrIOU.wRollRatio AS wIOURatioAmt
		  , rtdrCIO.wRollRatio AS wCIOURatioAmt
		  , ISNULL(rtdrMIO.wRollRatio,0) AS wMIOURatioAmt

		  ,rtdrCAS.wRatio AS wCashRatio, rtdrCAP.wRatio AS wCapitalRatio, rtdrIOU.wRatio AS wIOURatio, rtdrCIO.wRatio AS wCIOURatio, rtdrMIO.wRatio AS wMIOURatio, u.wCName AS wUpdCName 
		  ,rt.wChipCode, ISNULL(rtd.wIsMthInterestRoll, 'N') AS wIsMthInterestRoll, ISNULL(rtd.wIsLocalCapital, 'N') AS wIsLocalCapital
		  ,rt.wRefNoOperate, rt.wRefNoForeign, rt.wRefNoBPlay, rtd.wSettleInstantTranNo, rtd.wCageDailyBal, rt.wPlayType, ISNULL(rt.wCustType, 'N') AS wCustType, rt.wTelbSessionID, rtd.wCageMthBal, rtd.wAuthBy
		  ,rtd.wRollSource,rtd.wGuid,
		  rt.wShowType
		FROM dbo.eRollTranDtl AS rtd INNER JOIN             
             dbo.eRollTran AS rt ON rtd.wTranNo = rt.wTranNo LEFT OUTER JOIN
             dbo.eRollTranDtlRatio AS rtdrCAS ON rtdrCAS.wReferRID = rtd.RowID AND rtdrCAS.wRollTypeCode = 'C' LEFT OUTER JOIN
             dbo.eRollTranDtlRatio AS rtdrCAP ON rtdrCAP.wReferRID = rtd.RowID AND rtdrCAP.wRollTypeCode = 'S' LEFT OUTER JOIN
             dbo.eRollTranDtlRatio AS rtdrIOU ON rtdrIOU.wReferRID = rtd.RowID AND rtdrIOU.wRollTypeCode = 'I' LEFT OUTER JOIN
             dbo.eRollTranDtlRatio AS rtdrCIO ON rtdrCIO.wReferRID = rtd.RowID AND rtdrCIO.wRollTypeCode = 'CI' LEFT OUTER JOIN
			 dbo.eRollTranDtlRatio AS rtdrMIO ON rtdrMIO.wReferRID = rtd.RowID AND rtdrMIO.wRollTypeCode = 'MI' LEFT OUTER JOIN
             dbo.mAgent AS a ON rt.wAgentCodeIn = a.wAgentCodeIn AND a.wStatus = 'A' LEFT OUTER JOIN
             dbo.mUsr AS u WITH (NOLOCK) ON u.RowID = rtd.wUpdBy LEFT JOIN
			 dbo.mCage AS c ON rtd.wCageCodeIn = c.wCageCodeIn 
		 WHERE rtd.wTranNo = @pTranNo ORDER BY wSeqNo DESC;
END
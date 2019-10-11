SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*
	exec spq.GetRollTranDtlByTranNo '10000000160366'
	exec [spqGetCounterRollingRollTran] 10 ,'', '-1'
*/
CREATE PROCEDURE [spq].[GetRollTranDtlByTranNo_CheckOut]
(
	/*版面:賬房轉碼*/
	@pTranNo varchar(14) -- get outstanding when = -1, otherwise get by tranNo
)
AS
BEGIN
	SET NOCOUNT ON;

	;With cteAllRollTran AS
	(
		Select RowID, wCardCode, wCounter, wAgentStaffName, wInDateTime, wOutDateTime, wChipCode, wRefNoOperate, wRefNoForeign,
		wRefNoBPlay, wPlayType, wShowType, wTranNo, wCustType, wTelbSessionID, wAgentCodeIn, wSettleCurrCode
		from arch.vwRollTran WITH (nolock)
		UNION ALL
		Select RowID, wCardCode, wCounter, wAgentStaffName, wInDateTime, wOutDateTime, wChipCode, wRefNoOperate, wRefNoForeign,
		wRefNoBPlay, wPlayType, wShowType, wTranNo, wCustType, wTelbSessionID, wAgentCodeIn, wSettleCurrCode 
		from dbo.eRollTran WITH (nolock)
	), cteAllRollTranDtl AS
	(
		Select RowID, wCompNo, wCageCodeIn, wTranNo, wSeqNo, wDate, wShift, wRollDateTime, wCashType, wRolling, wDailyBal, 
		wMthBal, wRemark, wSetType,wUpdBy, wUpdDt, wPrtPage, wPrtRow, wYear, wMonth, wIOURefNo, wPeriodCodeIn,
		wRollTranBal, wCurrCode, wAgentCodeIn, wIsMthInterestRoll, wIsLocalCapital, wSettleInstantTranNo, wCageDailyBal,
		wRollSource, wGuid, wCageMthBal, wAuthBy, wPlaceUpdBy
		from arch.vwRollTranDtl WITH (nolock)
		UNION ALL
		Select RowID, wCompNo, wCageCodeIn, wTranNo, wSeqNo, wDate, wShift, wRollDateTime, wCashType, wRolling, wDailyBal, 
		wMthBal, wRemark, wSetType,wUpdBy, wUpdDt, wPrtPage, wPrtRow, wYear, wMonth, wIOURefNo, wPeriodCodeIn,
		wRollTranBal, wCurrCode, wAgentCodeIn, wIsMthInterestRoll, wIsLocalCapital, wSettleInstantTranNo, wCageDailyBal,
		wRollSource, wGuid, wCageMthBal, wAuthBy, wPlaceUpdBy 
		from dbo.eRollTranDtl WITH (nolock)
	), 
	cteAllRollTranDtlWithIOURefNo AS
	(
	   Select rtd.RowID, rtd.wCompNo, rtd.wCageCodeIn, rtd.wTranNo, rtd.wSeqNo,rtd.wDate, rtd.wShift, rtd.wRollDateTime, rtd.wCashType, rtd.wRolling, rtd.wDailyBal, 
		rtd.wMthBal, rtd.wRemark, rtd.wSetType,rtd.wUpdBy, rtd.wUpdDt, rtd.wPrtPage, rtd.wPrtRow, rtd.wYear, rtd.wMonth, rtdi.wIOURefNo, rtd.wPeriodCodeIn,
		rtd.wRollTranBal, rtd.wCurrCode, rtd.wAgentCodeIn, rtd.wIsMthInterestRoll, rtd.wIsLocalCapital, rtd.wSettleInstantTranNo, rtd.wCageDailyBal,
		rtd.wRollSource, rtd.wGuid, rtd.wCageMthBal, rtd.wAuthBy, rtd.wPlaceUpdBy 
		from cteAllRollTranDtl rtd WITH (nolock)
		Left JOIN eRollTranDtlIOU rtdi ON rtd.RowID = rtdi.wReferRID
	),
	cteAllRollTranDtlWithIOURefNoV2 AS
	(
	    SELECT DISTINCT rtd.RowID, rtd.wCompNo, rtd.wCageCodeIn, rtd.wTranNo, rtd.wSeqNo,rtd.wDate, rtd.wShift, rtd.wRollDateTime, rtd.wCashType, rtd.wRolling, rtd.wDailyBal, 
		rtd.wMthBal, rtd.wRemark, rtd.wSetType,rtd.wUpdBy, rtd.wUpdDt, rtd.wPrtPage, rtd.wPrtRow, rtd.wYear, rtd.wMonth, 
		wIOURefNo = STUFF((SELECT ',' +  wIOURefNo
                          FROM cteAllRollTranDtlWithIOURefNo AS rtd2 WHERE rtd2.RowID = rtd.RowID
                          FOR XML PATH('')), 1, 1, ''),
		rtd.wPeriodCodeIn,
		rtd.wRollTranBal, rtd.wCurrCode, rtd.wAgentCodeIn, rtd.wIsMthInterestRoll, rtd.wIsLocalCapital, rtd.wSettleInstantTranNo, rtd.wCageDailyBal,
		rtd.wRollSource, rtd.wGuid, rtd.wCageMthBal, rtd.wAuthBy, rtd.wPlaceUpdBy 
		FROM cteAllRollTranDtlWithIOURefNo AS rtd
	),	
	cteAllRollTranDtlRatio AS (
		SELECT wRollTypeCode, wReferRID, wRollRatio, wRollInput, wRatio FROM dbo.eRollTranDtlRatio AS ertdr
		UNION ALL
		SELECT wRollTypeCode, wReferRID, wRollRatio, wRollInput, wRatio FROM arch.vwRollTranDtlRatio AS vrtdr
	)
	SELECT TOP 1 rtd.RowID, rtd.wCompNo, rtd.wCageCodeIn, rtd.wTranNo, rtd.wSeqNo, 
		 rtd.wDate, rtd.wShift, rtd.wRollDateTime, rtd.wCashType, 
		 rtd.wRolling, rtd.wDailyBal, rtd.wMthBal, rtd.wRemark, rtd.wSetType,rtd.wUpdBy, rtd.wUpdDt, rtd.wPrtPage, rtd.wPrtRow,
		  rtd.wYear, rtd.wMonth, rtd.wIOURefNo, rt.wCardCode, rtd.wPeriodCodeIn, rtd.wCurrCode, rt.wCounter, rt.wAgentStaffName,
		   -- CASE WHEN rtd.wRollTranBal IS NULL THEN (SELECT SUM(wRolling) FROM dbo.eRolltranDtl WHERE wTranNo = rtd.wTranNo AND wSeqNo <= rtd.wSeqNo )ELSE rtd.wRollTranBal END AS wRollTranRolling, 
		   (SELECT SUM(wRolling) FROM dbo.eRolltranDtl WHERE wTranNo = rtd.wTranNo AND wSeqNo <= rtd.wSeqNo ) AS wRollTranRolling,
		   rtd.wAgentCodeIn, a.wAgentCode, rt.wInDateTime, rt.wOutDateTime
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
		  rt.wShowType, rt.wSettleCurrCode, rtd.wPlaceUpdBy
		FROM cteAllRollTranDtlWithIOURefNoV2 AS rtd WITH (NOLOCK) INNER JOIN             
             cteAllRollTran AS rt WITH (NOLOCK) ON rtd.wTranNo = rt.wTranNo LEFT OUTER JOIN
             cteAllRollTranDtlRatio AS rtdrCAS ON rtdrCAS.wReferRID = rtd.RowID AND rtdrCAS.wRollTypeCode = 'C' LEFT OUTER JOIN
             cteAllRollTranDtlRatio AS rtdrCAP ON rtdrCAP.wReferRID = rtd.RowID AND rtdrCAP.wRollTypeCode = 'S' LEFT OUTER JOIN
             cteAllRollTranDtlRatio AS rtdrIOU ON rtdrIOU.wReferRID = rtd.RowID AND rtdrIOU.wRollTypeCode = 'I' LEFT OUTER JOIN
             cteAllRollTranDtlRatio AS rtdrCIO ON rtdrCIO.wReferRID = rtd.RowID AND rtdrCIO.wRollTypeCode = 'CI' LEFT OUTER JOIN
		   cteAllRollTranDtlRatio AS rtdrMIO ON rtdrMIO.wReferRID = rtd.RowID AND rtdrMIO.wRollTypeCode = 'MI' LEFT OUTER JOIN
             dbo.mAgent AS a ON rt.wAgentCodeIn = a.wAgentCodeIn AND a.wStatus = 'A' LEFT OUTER JOIN
             dbo.mUsr AS u WITH (NOLOCK) ON u.RowID = rtd.wUpdBy LEFT JOIN
			 dbo.mCage AS c ON rtd.wCageCodeIn = c.wCageCodeIn 
		 WHERE rtd.wTranNo = @pTranNo ORDER BY wSeqNo DESC;
END




GO

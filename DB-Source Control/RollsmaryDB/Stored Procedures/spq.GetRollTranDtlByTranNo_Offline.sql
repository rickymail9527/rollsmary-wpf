SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*
	exec spq.GetRollTranDtlByTranNo '1000280348'
	exec [spqGetCounterRollingRollTran] 10 ,'', '-1'
*/
CREATE PROCEDURE [spq].[GetRollTranDtlByTranNo_Offline]
(
	/*版面:賬房轉碼*/
	@pTranNo varchar(14) -- get outstanding when = -1, otherwise get by tranNo
)
AS
BEGIN
	SET NOCOUNT ON;

	;With cteAllWriteRollTran AS (
		Select RowID, wCardCode, wCounter, wAgentStaffName, wInDateTime, wOutDateTime, wChipCode, wRefNoOperate, wRefNoForeign,
		wRefNoBPlay, wPlayType, wShowType, wTranNo, wCustType, wTelbSessionID, wAgentCodeIn, wSettleCurrCode
		from RollsMary_Offline.arch.vwRollTran WITH (nolock)
		UNION ALL
		Select RowID, wCardCode, wCounter, wAgentStaffName, wInDateTime, wOutDateTime, wChipCode, wRefNoOperate, wRefNoForeign,
		wRefNoBPlay, wPlayType, wShowType, wTranNo, wCustType, wTelbSessionID, wAgentCodeIn, wSettleCurrCode 
		from RollsMary_Offline.dbo.eRollTran WITH (nolock)		
	), cteAllReadRollTran AS (
		Select vrt.RowID, vrt.wCardCode, vrt.wCounter, vrt.wAgentStaffName, vrt.wInDateTime, vrt.wOutDateTime, vrt.wChipCode, vrt.wRefNoOperate, vrt.wRefNoForeign,
		vrt.wRefNoBPlay, vrt.wPlayType, vrt.wShowType, vrt.wTranNo, vrt.wCustType, vrt.wTelbSessionID, vrt.wAgentCodeIn, vrt.wSettleCurrCode
		from RollsMary.arch.vwRollTran vrt WITH (nolock)
		LEFT JOIN cteAllWriteRollTran wrt ON vrt.wTranNo = wrt.wTranNo
		WHERE wrt.wTranNo IS NULL
		UNION ALL
		Select ert.RowID, ert.wCardCode, ert.wCounter, ert.wAgentStaffName, ert.wInDateTime, ert.wOutDateTime, ert.wChipCode, ert.wRefNoOperate, ert.wRefNoForeign,
		ert.wRefNoBPlay, ert.wPlayType, ert.wShowType, ert.wTranNo, ert.wCustType, ert.wTelbSessionID, ert.wAgentCodeIn, ert.wSettleCurrCode 
		from RollsMary.dbo.eRollTran ert WITH (nolock)		
		LEFT JOIN cteAllWriteRollTran wrt ON ert.wTranNo = wrt.wTranNo
		WHERE wrt.wTranNo IS NULL
	), cteAllRollTran AS
	(
		SELECT * FROM cteAllWriteRollTran
		UNION ALL
		SELECT * FROM cteAllReadRollTran
	), cteAllRollTranDtl AS
	(
		Select RowID, wCompNo, wCageCodeIn, wTranNo, wSeqNo, wDate, wShift, wRollDateTime, wCashType, wRolling, wDailyBal, 
		wMthBal, wRemark, wSetType,wUpdBy, wUpdDt, wPrtPage, wPrtRow, wYear, wMonth, wIOURefNo, wPeriodCodeIn,
		wRollTranBal, wCurrCode, wAgentCodeIn, wIsMthInterestRoll, wIsLocalCapital, wSettleInstantTranNo, wCageDailyBal,
		wRollSource, wGuid, wCageMthBal, wAuthBy
		from RollsMary.arch.vwRollTranDtl WITH (nolock)
		UNION ALL
		Select RowID, wCompNo, wCageCodeIn, wTranNo, wSeqNo, wDate, wShift, wRollDateTime, wCashType, wRolling, wDailyBal, 
		wMthBal, wRemark, wSetType,wUpdBy, wUpdDt, wPrtPage, wPrtRow, wYear, wMonth, wIOURefNo, wPeriodCodeIn,
		wRollTranBal, wCurrCode, wAgentCodeIn, wIsMthInterestRoll, wIsLocalCapital, wSettleInstantTranNo, wCageDailyBal,
		wRollSource, wGuid, wCageMthBal, wAuthBy 
		from RollsMary.dbo.eRollTranDtl WITH (nolock)
		UNION ALL
		Select RowID, wCompNo, wCageCodeIn, wTranNo, wSeqNo, wDate, wShift, wRollDateTime, wCashType, wRolling, wDailyBal, 
		wMthBal, wRemark, wSetType,wUpdBy, wUpdDt, wPrtPage, wPrtRow, wYear, wMonth, wIOURefNo, wPeriodCodeIn,
		wRollTranBal, wCurrCode, wAgentCodeIn, wIsMthInterestRoll, wIsLocalCapital, wSettleInstantTranNo, wCageDailyBal,
		wRollSource, wGuid, wCageMthBal, wAuthBy
		from RollsMary_Offline.arch.vwRollTranDtl WITH (nolock)
		UNION ALL
		Select RowID, wCompNo, wCageCodeIn, wTranNo, wSeqNo, wDate, wShift, wRollDateTime, wCashType, wRolling, wDailyBal, 
		wMthBal, wRemark, wSetType,wUpdBy, wUpdDt, wPrtPage, wPrtRow, wYear, wMonth, wIOURefNo, wPeriodCodeIn,
		wRollTranBal, wCurrCode, wAgentCodeIn, wIsMthInterestRoll, wIsLocalCapital, wSettleInstantTranNo, wCageDailyBal,
		wRollSource, wGuid, wCageMthBal, wAuthBy 
		from RollsMary_Offline.dbo.eRollTranDtl WITH (nolock)
	), cteAllRollTranDtlRatio AS (
		SELECT wRollTypeCode, wReferRID, wRollRatio, wRollInput, wRatio FROM RollsMary.dbo.eRollTranDtlRatio AS ertdr
		UNION ALL		
		SELECT wRollTypeCode, wReferRID, wRollRatio, wRollInput, wRatio FROM RollsMary.arch.vwRollTranDtlRatio AS vrtdr
		UNION ALL
		SELECT wRollTypeCode, wReferRID, wRollRatio, wRollInput, wRatio FROM RollsMary_Offline.dbo.eRollTranDtlRatio AS ertdr
		UNION ALL
		SELECT wRollTypeCode, wReferRID, wRollRatio, wRollInput, wRatio FROM RollsMary_Offline.arch.vwRollTranDtlRatio AS vrtdr
	)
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
		  rt.wShowType, rt.wSettleCurrCode
		FROM cteAllRollTranDtl AS rtd WITH (NOLOCK) INNER JOIN             
             cteAllRollTran AS rt WITH (NOLOCK) ON rtd.wTranNo = rt.wTranNo LEFT OUTER JOIN
             cteAllRollTranDtlRatio AS rtdrCAS ON rtdrCAS.wReferRID = rtd.RowID AND rtdrCAS.wRollTypeCode = 'C' LEFT OUTER JOIN
             cteAllRollTranDtlRatio AS rtdrCAP ON rtdrCAP.wReferRID = rtd.RowID AND rtdrCAP.wRollTypeCode = 'S' LEFT OUTER JOIN
             cteAllRollTranDtlRatio AS rtdrIOU ON rtdrIOU.wReferRID = rtd.RowID AND rtdrIOU.wRollTypeCode = 'I' LEFT OUTER JOIN
             cteAllRollTranDtlRatio AS rtdrCIO ON rtdrCIO.wReferRID = rtd.RowID AND rtdrCIO.wRollTypeCode = 'CI' LEFT OUTER JOIN
		   cteAllRollTranDtlRatio AS rtdrMIO ON rtdrMIO.wReferRID = rtd.RowID AND rtdrMIO.wRollTypeCode = 'MI' LEFT OUTER JOIN
             RollsMary.dbo.mAgent AS a ON rt.wAgentCodeIn = a.wAgentCodeIn AND a.wStatus = 'A' LEFT OUTER JOIN
             RollsMary.dbo.mUsr AS u WITH (NOLOCK) ON u.RowID = rtd.wUpdBy LEFT JOIN
			 RollsMary.dbo.mCage AS c ON rtd.wCageCodeIn = c.wCageCodeIn 
		 WHERE rtd.wTranNo = @pTranNo ORDER BY wSeqNo DESC;
END
GO

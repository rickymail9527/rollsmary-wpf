SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetRollTranDtlByTran] (
	@pTranNo VARCHAR(14)
)
WITH RECOMPILE
AS
BEGIN
	SET NOCOUNT ON;

	;With cteAllRollTran AS
	(
		Select vrt.RowID, vrt.wAgentCodeIn, vrt.wTranNo, vrt.wCardCode, vrt.wCurrCode, vrt.wChipCode, vrt.wAgentStaffName, vrt.wIsGrpFirst, vrt.wIsCageFirst, vrt.wInDateTime, 
		vrt.wOutDateTime, vrt.wCustWinLoss,vrt.wRefNoBPlay, vrt.wRefNoForeign, vrt.wRefNoOperate, vrt.wCounter
		from arch.vwRollTran vrt WITH (nolock)
		WHERE vrt.wTranNo = @pTranNo
		UNION ALL
		Select ert.RowID, ert.wAgentCodeIn, ert.wTranNo, ert.wCardCode, ert.wCurrCode, ert.wChipCode, ert.wAgentStaffName, ert.wIsGrpFirst, ert.wIsCageFirst, ert.wInDateTime, 
		ert.wOutDateTime, ert.wCustWinLoss, ert.wRefNoBPlay, ert.wRefNoForeign, ert.wRefNoOperate, ert.wCounter 
		from dbo.eRollTran ert WITH (nolock)
		WHERE ert.wTranNo = @pTranNo
	), cteAllRollTranDtl AS
	(
		Select vrtd.RowID,vrtd.wCompNo,vrtd.wCageCodeIn,vrtd.wTranNo,vrtd.wSeqNo,vrtd.wDate,vrtd.wShift,vrtd.wRollDateTime,vrtd.wCashType,vrtd.wRolling,vrtd.wDailyBal,vrtd.wMthBal,
		vrtd.wRemark,vrtd.wSetType,vrtd.wUpdBy,vrtd.wUpdDt,vrtd.wPrtPage,vrtd.wPrtRow,vrtd.wYear,vrtd.wMonth,vrtd.wIOURefNo,vrtd.wPeriodCodeIn,vrtd.wFxRate,vrtd.wSettleInstantTranNo,
		vrtd.wCageDailyBal,vrtd.wCageMthBal,vrtd.wIsMthInterestRoll,vrtd.wIsLocalCapital,vrtd.wRollTranBal
		from arch.vwRollTranDtl vrtd WITH (nolock)
		WHERE vrtd.wTranNo = @pTranNo
		UNION ALL
		Select RowID,wCompNo,wCageCodeIn,wTranNo,wSeqNo,wDate,wShift,wRollDateTime,wCashType,wRolling,wDailyBal,wMthBal,
		wRemark,wSetType,wUpdBy,wUpdDt,wPrtPage,wPrtRow,wYear,wMonth,wIOURefNo,wPeriodCodeIn,wFxRate,wSettleInstantTranNo,
		wCageDailyBal,wCageMthBal,wIsMthInterestRoll,wIsLocalCapital,wRollTranBal
		from dbo.eRollTranDtl WITH (nolock)
		WHERE dbo.eRollTranDtl.wTranNo = @pTranNo
	), cteAllRollTranDtlRatio AS (
		SELECT ertdr.wRollTypeCode, ertdr.wReferRID, ertdr.wRollRatio, ertdr.wRollInput, ertdr.wRatio 
		FROM cteAllRollTranDtl cartd
		INNER JOIN dbo.eRollTranDtlRatio AS ertdr ON cartd.RowID = ertdr.wReferRID
		UNION ALL
		SELECT vrtdr.wRollTypeCode, vrtdr.wReferRID, vrtdr.wRollRatio, vrtdr.wRollInput, vrtdr.wRatio 
		FROM cteAllRollTranDtl cartd
		INNER JOIN  arch.vwRollTranDtlRatio AS vrtdr ON cartd.RowID = vrtdr.wReferRID
	)
	SELECT COUNT(rtd.RowID) OVER () AS wCnt
		,rtd.RowID
		,rtd.wCompNo
		,rtd.wCageCodeIn
		,rtd.wTranNo
		,rtd.wSeqNo
		,rtd.wDate
		,rtd.wShift
		,rtd.wRollDateTime
		,rtd.wCashType
		,rtd.wRolling
		,rtd.wDailyBal
		,rtd.wMthBal
		,rtd.wRemark
		,rtd.wSetType
		,rtd.wUpdBy
		,rtd.wUpdDt
		,rtd.wPrtPage
		,rtd.wPrtRow
		,rtd.wYear
		,rtd.wMonth
		,rtd.wIOURefNo
		,rt.wCardCode
		,rtd.wPeriodCodeIn
		,rt.wCurrCode
		,rtd.wFxRate
		,rtd.wSettleInstantTranNo
		,rt.wCounter
		,rt.wAgentStaffName
		,rtd.wRollTranBal AS wRollTranRolling
		,a.wAgentCodeIn
		,a.wAgentCode
		,a.wAgentCode_Old
		,a.wAgentCode_Src
		,a.wCName
		,a.wAgentCode_Display
		,a.wLineGrp
		,a.wSort1
		,a.wSort2
		,a.wSort3
		,c.wCName AS wCageCName
		,rtdrCAS.wRollInput AS wCashAmt
		,rtdrCAP.wRollInput AS wCapitalAmt
		,rtdrIOU.wRollInput AS wIOUAmt
		,rtdrCIO.wRollInput AS wCIOUAmt
		,rtdrMIO.wRollInput AS wMIOUAmt
		,rtdrCAS.wRollRatio AS wCashRatioAmt
		,rtdrCAP.wRollRatio AS wCapitalRatioAmt
		,rtdrIOU.wRollRatio AS wIOURatioAmt
		,rtdrCIO.wRollRatio AS wCIOURatioAmt
		,ISNULL(rtdrMIO.wRollInput ,0) AS wMIOURatioAmt
		,rtdrCAS.wRatio AS wCashRatio
		,rtdrCAP.wRatio AS wCapitalRatio
		,rtdrIOU.wRatio AS wIOURatio
		,rtdrCIO.wRatio AS wCIOURatio
		,rtdrMIO.wRatio AS wMIOURatio
		,u.wCName AS wUpdCName
		,rtd.wCageDailyBal
		,rtd.wCageMthBal
		,rt.wIsGrpFirst
		,rt.wIsCageFirst
		,rt.wInDateTime
		,rt.wOutDateTime
		,rt.wCustWinLoss
		,rt.wRefNoOperate
		,rt.wRefNoForeign
		,rt.wRefNoBPlay
		,ISNULL(rtd.wIsMthInterestRoll, 'N') AS wIsMthInterestRoll
		,ISNULL(rtd.wIsLocalCapital, 'N') AS wIsLocalCapital
		,rt.wChipCode
	FROM cteAllRollTranDtl AS rtd WITH (NOLOCK)
	LEFT OUTER JOIN dbo.mCage AS c
		ON rtd.wCageCodeIn = c.wCageCodeIn
	LEFT OUTER JOIN cteAllRollTran AS rt WITH (NOLOCK)
		ON rtd.wTranNo = rt.wTranNo
	LEFT OUTER JOIN cteAllRollTranDtlRatio AS rtdrCAS
		ON rtdrCAS.wReferRID = rtd.RowID
			AND rtdrCAS.wRollTypeCode = 'C'
	LEFT OUTER JOIN cteAllRollTranDtlRatio AS rtdrCAP
		ON rtdrCAP.wReferRID = rtd.RowID
			AND rtdrCAP.wRollTypeCode = 'S'
	LEFT OUTER JOIN cteAllRollTranDtlRatio AS rtdrIOU 
		ON rtdrIOU.wReferRID = rtd.RowID
			AND rtdrIOU.wRollTypeCode = 'I'
	LEFT OUTER JOIN cteAllRollTranDtlRatio AS rtdrCIO 
		ON rtdrCIO.wReferRID = rtd.RowID
			AND rtdrCIO.wRollTypeCode = 'CI'
	LEFT OUTER JOIN cteAllRollTranDtlRatio AS rtdrMIO 
		ON rtdrMIO.wReferRID = rtd.RowID
			AND rtdrMIO.wRollTypeCode = 'MI'
	LEFT OUTER JOIN dbo.mAgent AS a 
		ON rt.wAgentCodeIn = a.wAgentCodeIn
			AND a.wStatus = 'A'
	LEFT OUTER JOIN dbo.mUsr AS u WITH (NOLOCK)
		ON u.RowID = rtd.wUpdBy
	WHERE rtd.wSetType = 'KEY'
	AND rtd.wTranNo = @pTranNo
	ORDER BY rtd.wSeqNo DESC
END

GO

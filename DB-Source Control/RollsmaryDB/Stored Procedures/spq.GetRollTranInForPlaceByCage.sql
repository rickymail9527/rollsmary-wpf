SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRollTranInForPlaceByCage] (
	/*
		版面:場面-->場面管理右邊戶口列表,ipad場面左邊列表未入場客人新增時候的查詢

		EXEC [spq].[GetRollTranInForPlaceByCage] 10,'1000000001',N'',N'',N'','2017-12-31 00:00:00',NULL,99999,1
	*/
	@pCompNo INT,
	@pCageCodeIn VARCHAR(14),
	@pLineGrp NVARCHAR(10),
	@pPlaceExcludeLineGrp NVARCHAR(10),
	@pShowOffline VARCHAR(1),
	@pDate DATETIME,
	@pRowID BIGINT = 0,--ipad中場面左邊列表的未入場客人新增的時候需要
	@pPageSize INT = 20,
	@pPageNum INT = 1
	)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE @sExcludeLineGrp TABLE (
		RowID Bigint,
		wItem NVARCHAR(4000)
	)
	INSERT INTO @sExcludeLineGrp
	(
		RowID,
		wItem
	)
	SELECT RowId,
		   item 
	FROM dbo.fnSplit(@pPlaceExcludeLineGrp, 1);

	WITH cteAllRollTran AS
	(
		Select RowID, wCompNo, wCageCodeIn, wTranNo, wDate, wShift, wInDateTime, wOutDateTime, wCounter, wRollCount, wChipCode,
		wAgentCodeIn, wCurrCode, wFxRate, wCardCode, wRolling, wRollingKey, wCustWinLoss, wStatus, wStatus_Place, wStatus_SMS,
		wPeriodCodeIn, wUpdBy, wUpdDt, wAgentStaffName, wIsOperateTran, wIsCageFirst, wIsGrpFirst, wRefNoOperate, wRefNoForeign, 
		wRefNoBPlay, wTelbSessionID
		from arch.vwRollTran WITH (nolock)
		UNION ALL
		Select RowID, wCompNo, wCageCodeIn, wTranNo, wDate, wShift, wInDateTime, wOutDateTime, wCounter, wRollCount, wChipCode,
		wAgentCodeIn, wCurrCode, wFxRate, wCardCode, wRolling, wRollingKey, wCustWinLoss, wStatus, wStatus_Place, wStatus_SMS,
		wPeriodCodeIn, wUpdBy, wUpdDt, wAgentStaffName, wIsOperateTran, wIsCageFirst, wIsGrpFirst, wRefNoOperate, wRefNoForeign, 
		wRefNoBPlay, wTelbSessionID 
		from dbo.eRollTran WITH (nolock)
	), cteAllRollTranDtl AS
	(
		Select RowID, wTranNo, wSeqNo, wSetType from arch.vwRollTranDtl WITH (nolock)
		UNION ALL
		Select RowID, wTranNo, wSeqNo, wSetType from dbo.eRollTranDtl WITH (nolock)
	),
	cteAllCustExternalRoll AS
	(
		SELECT ecer.RowID, ecer.wTotRollingAmt, ecer.wCustomerRid, ecer.wRollTranRid FROM dbo.eCustExternalRoll AS ecer
		UNION
		SELECT vcer.RowID, vcer.wTotRollingAmt, vcer.wCustomerRid, vcer.wRollTranRid FROM arch.vwCustExternalRoll AS vcer
	),
	cteAllCustWinLossTran AS 
	(
		SELECT ecwlt.RowID, ecwlt.wRollTranNo, ecwlt.wWinLoss FROM dbo.eCustWinLossTran AS ecwlt WITH (nolock)
		UNION ALL
		SELECT vcwlt.RowID, vcwlt.wRollTranNo, vcwlt.wWinLoss FROM arch.vwCustWinLossTran AS vcwlt WITH (nolock)
	),
	cteAllOperateTranDtl AS (
		SELECT eotd.RowID, eotd.wStatusOperate, eotd.wStatusPlace, eotd.wAmount, eotd.wRolling, eotd.wWinLoss, eotd.wCapitalTemp, eotd.wRollTranNo FROM dbo.eOperateTranDtl AS eotd
		-- UNION ALL
		-- SELECT votd.RowID, votd.wStatusOperate, votd.wStatusPlace, votd.wAmount, votd.wRolling, votd.wWinLoss, votd.wCapitalTemp, votd.wRollTranNo FROM arch.vwOperateTranDtl AS votd
	),
	cteAllTelebetTran AS (
		SELECT RowID, wSessionID FROM dbo.eTelebetTran AS ett WITH (nolock)
		UNION ALL
		SELECT RowID, wSessionID FROM arch.vwTelebetTran AS vtt WITH (nolock)
	),
	cteAllRollTranDtlOperate AS (
		SELECT wTranNo FROM dbo.eRollTranDtlOperate AS ertdo
		UNION ALL
		SELECT wTranNo FROM arch.vwRollTranDtlOperate AS vrtdo
     ),
	 cteCustWinLossTran
	AS (
		SELECT cteAllCustWinLossTran.wRollTranNo,
			COUNT(*) AS wPlaceCount,
			SUM(cteAllCustWinLossTran.wWinLoss) AS wPlaceWinLoss
		FROM cteAllCustWinLossTran
		GROUP BY cteAllCustWinLossTran.wRollTranNo
		),
	cteRollTranDtl
	AS (
		SELECT MAX(cteAllRollTranDtl.wSeqNo) AS wSeqNo,
			cteAllRollTranDtl.wTranNo
		FROM cteAllRollTranDtl
		GROUP BY cteAllRollTranDtl.wTranNo
		HAVING COUNT(*) > 1
		),
	cteRollTran
	AS (
		SELECT DISTINCT rtd.wTranNo,
			'KEY' AS wSetType
		FROM cteAllRollTran rt
		INNER JOIN cteAllRollTranDtl rtd
			ON rt.wTranNo = rtd.wTranNo
		INNER JOIN cteRollTranDtl crtd
			ON rtd.wTranNo = crtd.wTranNo
				AND rtd.wSeqNo = crtd.wSeqNo
		WHERE rtd.wSetType = 'KEY'
		GROUP BY rtd.wTranNo,
			rtd.wSetType
		),
	cteHasOperate
	AS (
		SELECT wTranNo,
			COUNT(*) AS wOpCnt
		FROM cteAllRollTranDtlOperate
		GROUP BY wTranNo
		)
	SELECT COUNT(rt.RowID) OVER () AS wCnt,
		rt.RowID,
		rt.wCompNo,
		rt.wCageCodeIn,
		rt.wTranNo,
		rt.wDate,
		rt.wShift,
		rt.wInDateTime,
		rt.wOutDateTime,
		rt.wCounter,
		rt.wRollCount,
		rt.wChipCode,
		rt.wAgentCodeIn,
		rt.wCurrCode,
		rt.wFxRate,
		rt.wCardCode,
		rt.wRolling,
		rt.wRollingKey,
		rt.wCustWinLoss,
		rt.wStatus,
		ISNULL(rt.wStatus_Place, N'O') AS wStatus_Place,
		rt.wStatus_SMS,
		rt.wPeriodCodeIn,
		rt.wUpdBy,
		rt.wUpdDt,
		rt.wAgentStaffName,
		rt.wIsOperateTran,
		a.wAgentCode,
		a.wCName,
		a.wNickName,
		a.wLineGrp,
		a.wType AS wAgentType,
		a.wSort1,
		a.wSort2,
		a.wSort3,
		rt.wRollingKey AS wCapital,
		rt.wIsCageFirst,
		rt.wIsGrpFirst,
		rt.wRefNoOperate,
		rt.wRefNoForeign,
		rt.wRefNoBPlay,
		cwt.wPlaceCount,
		cwt.wPlaceWinLoss,
		a.wAgentCode_Display,
		otd.RowID AS wOperateTranDtlRID,
		otd.wStatusOperate AS wOpStatusOperate,
		otd.wStatusPlace AS wOpStatusPlace,
		otd.wAmount AS wOpAmount,
		otd.wRolling AS wOpRolling,
		otd.wWinLoss AS wOpWinLoss,
		otd.wCapitalTemp AS wOpCapitalTemp,
		hasOp.wOpCnt,
		mc.wCName AS wCageName,
		cteRt.wSetType AS wSetType,
		(CASE WHEN ((rt.wTelbSessionID = 0 OR rt.wTelbSessionID = 9999999999) OR ett.wSessionID IS NOT NULL) THEN -1 ELSE rt.wTelbSessionID END) AS wTelbSessionID,
		ecer.RowID AS wCustExternalRollRid,
		ecer.wTotRollingAmt AS wCustExternalRollCapitalAmt,
		ecer.wCustomerRid AS wCustExternalRollCustRid,
		mce.wCustomerID AS wCustExternalCustID
	FROM cteAllRollTran rt
	LEFT JOIN cteRollTran cteRt
		ON rt.wTranNo = cteRt.wTranNo
	LEFT OUTER JOIN dbo.mAgent AS a WITH (NOLOCK)
		ON rt.wAgentCodeIn = a.wAgentCodeIn
			AND a.wStatus = 'A'
	LEFT OUTER JOIN cteCustWinLossTran AS cwt
		ON cwt.wRollTranNo = rt.wTranNo
	LEFT OUTER JOIN cteAllOperateTranDtl AS otd
		ON otd.wRollTranNo = rt.wTranNo
	LEFT OUTER JOIN cteHasOperate AS hasOp
		ON hasOp.wTranNo = rt.wTranNo
	LEFT OUTER JOIN dbo.mCage AS mc
		ON mc.wCageCodeIn = rt.wCageCodeIn
			AND mc.wStatus = 'A'
	LEFT JOIN cteAllCustExternalRoll ecer
		ON ecer.wRollTranRid = rt.RowID
	LEFT JOIN dbo.mCustExternal mce
		ON mce.wCustomerRid = ecer.wCustomerRid
	LEFT JOIN cteAllTelebetTran ett 
		ON ett.wSessionID = rt.wTelbSessionID AND ett.wSessionID <> 0
	WHERE rt.wCompNo = @pCompNo
		AND rt.wCageCodeIn = @pCageCodeIn
		AND (ISNULL(rt.wStatus_SMS, '') = '')
		AND a.wType = 'AGENT'
		AND (
			a.wLineGrp = @pLineGrp
			OR a.wViewGrp = @pLineGrp  --R#30577 LineGrp處理 加上wViewGrp
			OR @pLineGrp = ''
			)
		AND (a.wLineGrp NOT IN (SELECT selg.wItem FROM @sExcludeLineGrp selg) OR (rt.wStatus = 'C' AND ISNULL(cwt.wPlaceCount, 0) > 0 ))
		AND (ISNULL(@pRowID, 0) = 0 OR rt.RowID = @pRowID)
	ORDER BY wStatus_Place,
		a.wAgentCode OFFSET @pPageSize * (@pPageNum - 1) ROWS

	FETCH NEXT @pPageSize ROWS ONLY
END


GO

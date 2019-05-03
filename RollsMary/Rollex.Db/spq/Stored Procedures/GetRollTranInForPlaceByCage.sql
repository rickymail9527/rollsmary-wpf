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

	WITH cteCustWinLossTran
	AS (
		SELECT wRollTranNo,
			COUNT(*) AS wPlaceCount,
			SUM(wWinLoss) AS wPlaceWinLoss
		FROM dbo.eCustWinLossTran
		GROUP BY wRollTranNo
		),
	cteRollTranDtl
	AS (
		SELECT MAX(wSeqNo) AS wSeqNo,
			wTranNo
		FROM eRollTranDtl
		GROUP BY wTranNo
		HAVING COUNT(*) > 1
		),
	cteRollTran
	AS (
		SELECT DISTINCT rtd.wTranNo,
			'KEY' AS wSetType
		FROM dbo.eRollTran rt
		INNER JOIN dbo.eRollTranDtl rtd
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
		FROM dbo.eRollTranDtlOperate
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
		(CASE WHEN (rt.wTelbSessionID = 0 OR rt.wTelbSessionID = 9999999999) THEN -1 ELSE rt.wTelbSessionID END) AS wTelbSessionID,
		ecer.RowID AS wCustExternalRollRid,
		ecer.wTotRollingAmt AS wCustExternalRollCapitalAmt,
		ecer.wCustomerRid AS wCustExternalRollCustRid,
		mce.wCustomerID AS wCustExternalCustID
	FROM dbo.eRollTran rt
	LEFT JOIN cteRollTran cteRt
		ON rt.wTranNo = cteRt.wTranNo
	LEFT OUTER JOIN dbo.mAgent AS a WITH (NOLOCK)
		ON rt.wAgentCodeIn = a.wAgentCodeIn
			AND a.wStatus = 'A'
	LEFT OUTER JOIN cteCustWinLossTran AS cwt
		ON cwt.wRollTranNo = rt.wTranNo
	LEFT OUTER JOIN dbo.eOperateTranDtl AS otd
		ON otd.wRollTranNo = rt.wTranNo
	LEFT OUTER JOIN cteHasOperate AS hasOp
		ON hasOp.wTranNo = rt.wTranNo
	LEFT OUTER JOIN dbo.mCage AS mc
		ON mc.wCageCodeIn = rt.wCageCodeIn
			AND mc.wStatus = 'A'
	LEFT JOIN dbo.eCustExternalRoll ecer
		ON ecer.wRollTranRid = rt.RowID
	LEFT JOIN dbo.mCustExternal mce
		ON mce.wCustomerRid = ecer.wCustomerRid
	WHERE rt.wCompNo = @pCompNo
		--rt.wCageCodeIn = @pCageCodeIn
		AND (ISNULL(rt.wStatus_SMS, '') = '')
		AND a.wType = 'AGENT'
		AND (
			a.wLineGrp = @pLineGrp
			OR a.wViewGrp = @pLineGrp  --R#30577 LineGrp處理 加上wViewGrp
			OR @pLineGrp = ''
			)
		AND (CHARINDEX(a.wLineGrp, @pPlaceExcludeLineGrp) <= 0)
		AND (ISNULL(@pRowID, 0) = 0 OR rt.RowID = @pRowID)
	ORDER BY wStatus_Place,
		a.wAgentCode OFFSET @pPageSize * (@pPageNum - 1) ROWS

	FETCH NEXT @pPageSize ROWS ONLY
END
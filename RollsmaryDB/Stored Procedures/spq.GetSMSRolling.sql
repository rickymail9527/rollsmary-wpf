SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

--EXEC [spq].[GetSMSRolling] 10000000010712
----------------------------------------------------------------------------------------
CREATE PROCEDURE [spq].[GetSMSRolling] (@pRollTranID AS BIGINT)
AS
BEGIN
	SET NOCOUNT ON

	DECLARE @sCNT AS INT,
		@sCapitalAmt AS NUMERIC(18, 4),
		@sCapitalRemark AS NVARCHAR(200),
		@sLeaveRemark AS NVARCHAR(200),
		@sAgentLine AS NVARCHAR(100) = '',
		@sOperateType as varchar(5),
		@sRollTranNo AS VARCHAR(14) = @pRollTranID -- Convert To Varchar

	SET @sCapitalAmt = NULL;
	SET @sCapitalRemark = '';
	SET @sLeaveRemark = '';

	SELECT @sCNT = COUNT(DISTINCT wBatchNo)
	FROM eCustWinLossTran cwt
	WHERE wRollTranNo = @sRollTranNo
	GROUP BY cwt.wBatchNo;

	-- All RollTran
	;WITH cteAllRollTran AS
	(
		SELECT RowID, wTranNo,  wCompNo, wCageCodeIn, wDate, wShift, wInDateTime, wOutDateTime, wCounter, wRollCount, wChipCode, wAgentCodeIn, 
        wCurrCode, wCardCode, wRolling, wCustWinLoss, wStatus, wStatus_Place, wStatus_SMS, wPeriodCodeIn, wUpdBy, wUpdDt, wTelbSessionID, wPlayType
		FROM arch.vwRollTran WITH (nolock)
		UNION ALL
		SELECT RowID, wTranNo,  wCompNo, wCageCodeIn, wDate, wShift, wInDateTime, wOutDateTime, wCounter, wRollCount, wChipCode, wAgentCodeIn, 
        wCurrCode, wCardCode, wRolling, wCustWinLoss, wStatus, wStatus_Place, wStatus_SMS, wPeriodCodeIn, wUpdBy, wUpdDt, wTelbSessionID, wPlayType
		FROM dbo.eRollTran WITH (nolock)
	)
	SELECT rt.* INTO #sAllRollTran
	FROM cteAllRollTran rt
	WHERE rt.rowid = @pRollTranID

	;WITH cteAllRollTranDtl AS
	(
		Select RowID, wTranNo, wRolling, wIOURefNo, wSetType
		from arch.vwRollTranDtl WITH (nolock)
		UNION ALL
		Select RowID, wTranNo, wRolling, wIOURefNo, wSetType
		from dbo.eRollTranDtl WITH (nolock)
	)
	SELECT rtd.* INTO #sAllRollTranDtl
	FROM cteAllRollTranDtl rtd WITH (nolock)	
	inner Join #sAllRollTran rt on rt.wTranNo = rtd.wTranNo

	SELECT TOP 1 @sAgentLine = ISNULL(a.wAgentCode_Old, '')
	FROM #sAllRollTran rt
	INNER JOIN mAgentLevel al
		ON rt.wAgentCodeIn = al.wAgentCodeIn
			AND al.wAgentCodeIn = al.wLvlAgentCodeIn
			AND al.wExpireYearMth = ''
	INNER JOIN mAgentLevel alGrp
		ON al.wShareLevel = alGrp.wShareLevel
			AND alGrp.wAgentCodeIn = al.wAgentCodeIn
			AND alGrp.wIsShareGrp = 'Y'
	INNER JOIN mAgent a
		ON alGrp.wLvlAgentCodeIn = a.wAgentCodeIn
			AND a.wGroupNo != ''
	WHERE rt.rowid = @pRollTranID
		AND al.wExpireYearMth = ''
		AND alGrp.wExpireYearMth = ''
	ORDER BY alGrp.wAgentLevel DESC

	IF @sCNT = 1
	BEGIN
		SELECT @sCapitalAmt = wCapitalAmt,
			@sCapitalRemark = wCapitalRemark,
			@sLeaveRemark = wLeaveRemark
		FROM eCustWinLossTran cwt
		WHERE wRollTranNo = @sRollTranNo
		ORDER BY cwt.wStartTime
	END
	ELSE
	BEGIN
		-- 臨時用
		SELECT @sCapitalRemark = CASE wOperateType WHEN 'OP' THEN N'營運' WHEN 'EXOP' THEN N'私營' ELSE '' END
		FROM eCustWinLossTran
		WHERE wRollTranNo = @sRollTranNo
	END

	SELECT @sOperateType = wOperateType FROM eCustWinLossTran
		WHERE wRollTranNo = @sRollTranNo

	SELECT rt.RowID,
		rt.wAgentCodeIn,
		rt.wCustWinLoss,
		rt.wRolling * ISNULL(ccp.wFxRate,1) AS wRolling,
		rt.wOutDateTime,
		rt.wCapitalCash,
		rt.wCapitalShare,
		rt.wCapitalIOU,
		rt.wCapitalCIOU,
		rt.wCapitalMIOU,
		rt.wCurrCode,
		@sCNT AS wCustWinLossCnt,
		@sCapitalAmt AS wCapitalAmt,
		@sCapitalRemark AS wCapitalRemark,
		@sLeaveRemark AS wLeaveRemark,
		--cwt.wCapitalAmt, cwt.wLeaveRemark,
		c.wCName AS wCageCName,
		a.wAgentCode,
		a.wCName AS wAgentCName,
		a.wEName AS wAgentEName,
		a.wAgentNo,
		aUp.wAgentCode AS wUpLvlAgentCode,
		rtd.wCapital,
		rtd.wIOUCnt,
		u.wUsrId,
		u.wCName AS wUpdByCName,
		CASE WHEN mc.RowID IS NULL THEN '' ELSE mc.wTelbCustomerID + ' ' + mc.wCustCName END AS wTelbCName,
		@sAgentLine AS wAgentLine
		,@sOperateType as wOperateType
	FROM 
		(SELECT        rt.RowID, rt.wCompNo, rt.wCageCodeIn, rt.wTranNo, rt.wDate, rt.wShift, rt.wInDateTime, rt.wOutDateTime, rt.wCounter, rt.wRollCount, rt.wChipCode, rt.wAgentCodeIn, 
                         rt.wCurrCode, rt.wCardCode, rt.wRolling, rt.wCustWinLoss, rt.wStatus, rt.wStatus_Place, rt.wStatus_SMS, rt.wPeriodCodeIn, rt.wUpdBy, rt.wUpdDt, rt.wTelbSessionID,
                         SUM(CASE WHEN rtdr.wRollTypeCode = 'C' THEN rtdr.wRollInput ELSE 0 END) AS wCapitalCash, 
                         SUM(CASE WHEN rtdr.wRollTypeCode = 'S' THEN rtdr.wRollInput ELSE 0 END) AS wCapitalShare, 
                         SUM(CASE WHEN rtdr.wRollTypeCode = 'I' THEN rtdr.wRollInput ELSE 0 END) AS wCapitalIOU, 
                         SUM(CASE WHEN rtdr.wRollTypeCode = 'CI' THEN rtdr.wRollInput ELSE 0 END) AS wCapitalCIOU,
						 SUM(CASE WHEN rtdr.wRollTypeCode = 'MI' THEN rtdr.wRollInput ELSE 0 END) AS wCapitalMIOU
		FROM            #sAllRollTran AS rt LEFT OUTER JOIN
		                         #sAllRollTranDtl AS rtd ON rt.wTranNo = rtd.wTranNo LEFT OUTER JOIN
		                         dbo.eRollTranDtlRatio AS rtdr ON rtd.RowID = rtdr.wReferRID
		WHERE        (rtd.wSetType = 'KEY' OR
		                         rtd.wSetType IS NULL)   OR
		                         ((rt.wRollCount = 0) OR (ISNULL(rt.wTelbSessionID,0) > 0 AND rt.wPlayType = 'TEL'))
		GROUP BY rt.RowID, rt.wCompNo, rt.wCageCodeIn, rt.wTranNo, rt.wDate, rt.wShift, rt.wInDateTime, rt.wOutDateTime, rt.wCounter, rt.wRollCount, rt.wChipCode, rt.wAgentCodeIn, 
                         rt.wCurrCode, rt.wCardCode, rt.wRolling, rt.wCustWinLoss, rt.wStatus, rt.wStatus_Place, rt.wStatus_SMS, rt.wPeriodCodeIn, rt.wUpdBy, rt.wUpdDt,rt.wTelbSessionID) AS rt
	LEFT JOIN mCage c
		ON c.wCageCodeIn = rt.wCageCodeIn
	LEFT JOIN mAgent a
		ON a.wAgentCodeIn = rt.wAgentCodeIn
	LEFT JOIN mAgent aUp
		ON aUp.wAgentCodeIn = a.wUpLvlAgentCodeIn
	LEFT JOIN mUsr u
		ON u.RowID = rt.wUpdBy
	LEFT JOIN (
		SELECT rtd.wTranNo,
			SUM(rtd.wRolling) AS wCapital,
			SUM(CASE WHEN rtd.wIOURefNo IS NOT NULL THEN 1 ELSE 0 END) AS wIOUCnt
		FROM #sAllRollTranDtl rtd
		WHERE rtd.wSetType = 'KEY'
		GROUP BY wTranNo
		) AS rtd
		ON rt.wTranNo = rtd.wTranNo
	LEFT JOIN mCustomerTelebetLog mctl
		ON mctl.wType = 'CUSTLOG'
			AND rt.wTelbSessionID = mctl.wSessionID
	LEFT JOIN mCustomer mc
		ON mc.RowID = mctl.wCustomerRID
	LEFT JOIN mChipCurrencyPeriod ccp
		ON rt.wCurrCode = ccp.wToCurrCode AND rt.wChipCode = ccp.wChipCode
	--LEFT JOIN dbo.eCustWinLossTran ecwlt 
	--	ON ecwlt.RowID = rt.RowID
	WHERE rt.RowID = @pRollTranID

	IF OBJECT_ID('tempdb..#sAllRollTran') IS NOT NULL
		DROP TABLE #sAllRollTran
	IF OBJECT_ID('tempdb..#sAllRollTranDtl') IS NOT NULL
		DROP TABLE #sAllRollTranDtl

END


GO

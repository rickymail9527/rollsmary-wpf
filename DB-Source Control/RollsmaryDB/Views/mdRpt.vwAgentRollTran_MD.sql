SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE VIEW [mdRpt].[vwAgentRollTran_MD]
--2019-05-28  有從 eTelebetTranInfo_EasyBet讀取EASTBET 的WINLOSS 跟ROLLING 的SP/View都要加上E城數據(TelebetTranDailySnapshot) 
AS
	WITH cteRollTran AS (
		SELECT
			ertd.wTranNo,
			--
			SUM(CASE WHEN ertdr.wRollTypeCode = 'C' THEN ertdr.wRollRatio ELSE 0 END) AS wRoll_C,
			SUM(CASE WHEN ertdr.wRollTypeCode = 'CI' THEN ertdr.wRollRatio ELSE 0 END) AS wRoll_CI,
			SUM(CASE WHEN ertdr.wRollTypeCode = 'I' THEN ertdr.wRollRatio ELSE 0 END) AS wRoll_I,
			SUM(CASE WHEN ertdr.wRollTypeCode = 'MI' THEN ertdr.wRollRatio ELSE 0 END) AS wRoll_MI,
			SUM(CASE WHEN ertdr.wRollTypeCode = 'S' THEN ertdr.wRollRatio ELSE 0 END) AS wRoll_S,
			SUM(ertdr.wRollRatio) AS wRoll_Total,
			--
			SUM(CASE WHEN ertdr.wRollTypeCode = 'C' AND ertd.wSetType = 'KEY' THEN ertdr.wRollRatio ELSE 0 END) AS wRoll_Key_C,
			SUM(CASE WHEN ertdr.wRollTypeCode = 'CI' AND ertd.wSetType = 'KEY' THEN ertdr.wRollRatio ELSE 0 END) AS wRoll_Key_CI,
			SUM(CASE WHEN ertdr.wRollTypeCode = 'I' AND ertd.wSetType = 'KEY' THEN ertdr.wRollRatio ELSE 0 END) AS wRoll_Key_I,
			SUM(CASE WHEN ertdr.wRollTypeCode = 'MI' AND ertd.wSetType = 'KEY' THEN ertdr.wRollRatio ELSE 0 END) AS wRoll_Key_MI,
			SUM(CASE WHEN ertdr.wRollTypeCode = 'S' AND ertd.wSetType = 'KEY' THEN ertdr.wRollRatio ELSE 0 END) AS wRoll_Key_S,
			SUM(CASE WHEN ertd.wSetType = 'KEY' THEN ertdr.wRollRatio ELSE 0 END) AS wRoll_Key_Total,
			--
			MAX(ertd.wYear) + MAX(ertd.wMonth) AS wYearMth
		FROM dbo.eRollTranDtl ertd
		INNER JOIN dbo.eRollTranDtlRatio ertdr
			ON ertdr.wReferRID = ertd.RowID
		WHERE 
			ISNULL(ertd.wSettleInstantTranNo, '') = '' 
		GROUP BY
			ertd.wTranNo
	),
	cteWinLoss AS (
		SELECT 
			ecwlt.wRollTranNo AS wTranNo, 
			SUM(ecwlt.wWinLoss) AS wWinLoss 
		FROM dbo.eCustWinLossTran ecwlt
		GROUP BY
			ecwlt.wRollTranNo
	),cteWinLossEasyBet AS
	(
		SELECT 
			ettieb.wSessionID,
			ett.wCurrCode,
			ettieb.wCompNo,
			ettieb.wCageCodeIn,
			SUM(ettieb.wWinLoss) AS wEasyBetWinLossSum
		FROM dbo.eTelebetTranInfo_EasyBet ettieb 
		INNER JOIN dbo.eTelebetTran ett ON ett.wSessionID = ettieb.wSessionID
		WHERE ettieb.wType = 'DAY_END_SETTLE'
		GROUP BY ettieb.wSessionID,
			  ett.wCurrCode,
			  ettieb.wCompNo,
			  ettieb.wCageCodeIn
	),
	--2019-05-28 E城數據 
	cteRollingWinLossSCMv3Snapshot AS (
	    SELECT ttds.AdmissionID AS wSessionID,
			tt.CurrCode AS wCurrCode,
			ttds.CompNo AS wCompNo,
			tt.CageCodeIn AS wCageCodeIn,
			SUM(ISNULL(ttds.WinLoss,0)) AS wSCMv3WinLossSum
		FROM SUNERP.dbo.TelebetTranDailySnapshot ttds
			   INNER JOIN SUNERP.dbo.TelebetTran tt ON tt.AdmissionID = ttds.AdmissionID
		GROUP BY ttds.AdmissionID, tt.CurrCode,ttds.CompNo,tt.CageCodeIn
		 ),
	cteMonthRate AS
    (
		SELECT wYearMth
			,wCurrCode
			,wToCurrCode
			,wFxRate
		FROM dbo.mCurrencyPeriod
		WHERE wToCurrCode = 'HKD'
			AND wType = 'MONTH'
    )
	SELECT 
		ma.wAgentCodeIn,
		ma.wAgentCode_Old,
		mc.wLocation,
		mc.wCompNo,
		ert.wInDateTime,
		ert.wOutDateTime,
		CASE WHEN ISNULL(ert.wShowType,'') IN ('', 'E', 'BX') THEN 'A' ELSE 'B' END AS wShowType,
		ert.wCurrCode,
		--
		cr.wRoll_C,
		cr.wRoll_CI,
		cr.wRoll_I,
		cr.wRoll_MI,
		cr.wRoll_S,
		cr.wRoll_Total,
		--
		ISNULL(cw.wWinLoss,0) + ISNULL(eb.wEasyBetWinLossSum,0) + ISNULL(ctw.wSCMv3WinLossSum,0) AS wWinLoss,
		cmr.wFxRate,
		--
		cr.wRoll_Key_C,
		cr.wRoll_Key_CI,
		cr.wRoll_Key_I,
		cr.wRoll_Key_MI,
		cr.wRoll_Key_S,
		cr.wRoll_Key_Total,
		CASE WHEN ISNULL(ert.wTelbSessionID,'') = '' THEN 'N' ELSE 'Y' END AS wIsTeleBet
	FROM dbo.eRollTran ert
	INNER JOIN dbo.mCompany mc
		ON mc.wCompNo = ert.wCompNo
	INNER JOIN dbo.mAgent ma
		ON ma.wAgentCodeIn = ert.wAgentCodeIn
	INNER JOIN cteRollTran cr
		ON cr.wTranNo = ert.wTranNo
	LEFT JOIN cteWinLoss cw
		ON cw.wTranNo = ert.wTranNo
	LEFT JOIN cteWinLossEasyBet eb
		ON eb.wSessionID = ert.wTelbSessionID
		AND ert.wCurrCode = eb.wCurrCode
		AND ert.wCompNo = eb.wCompNo
		AND ert.wCageCodeIn = eb.wCageCodeIn
    LEFT JOIN cteRollingWinLossSCMv3Snapshot ctw --2019-05-28 加上E城
	    ON ctw.wSessionID = ert.wTelbSessionID
		AND ert.wCurrCode = ctw.wCurrCode
		AND ert.wCompNo = ctw.wCompNo
		AND ert.wCageCodeIn = ctw.wCageCodeIn

	INNER JOIN cteMonthRate cmr
		ON cmr.wCurrCode = ert.wCurrCode
			AND cmr.wYearMth = cr.wYearMth
	WHERE ma.wLineGrp <> 'V' AND (ISNULL(ert.wInDateTime,GETDATE()) >= CONVERT(DATE, DATEADD(MONTH, DATEDIFF(MONTH, 0, DATEADD(MONTH, -6, GETDATE())),0)) OR ISNULL(ert.wOutDateTime,GETDATE()) >= CONVERT(DATE, DATEADD(MONTH, DATEDIFF(MONTH, 0, DATEADD(MONTH, -6, GETDATE())),0)))

GO

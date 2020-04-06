SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [test].[SUNCRM_GetAgentCreditV2MthDtl] (
    /*
		SUN CRM 1.5 GetAgentCreditV2 Month Dtl

		exec [Test].[SUNCRM_GetAgentCreditV2MthDtl] '1000010180'
	*/

    @pAgentCodeIn AS VARCHAR(14)
)
AS
BEGIN

--For dbml
/*
DECLARE @sTemp TABLE (
		wYearMth							VARCHAR(6),
		wHighestCreditSetAmountHKD			NUMERIC(18,4),
		wHighestCreditUseAmountHKD			NUMERIC(18,4),
		wMonthEndCreditAmountHKD			NUMERIC(18,4),
		wMonthEndExpiredMarkerAmountHKD		NUMERIC(18,4),
		wMonthEndNonExpiredMarkerAmountHKD	NUMERIC(18,4),
		wReturnMarkerAmountHKD				NUMERIC(18,4),
		wCashReturnMarkerAmountHKD			NUMERIC(18,4),
		wExpiredCount						INT,
		wRollingAndCreditRatio				NUMERIC(18,4)
)

SELECT
	*
FROM @sTemp
RETURN;
--*/
-- CurrLst 
SELECT
	wCurrCode
   ,wCName
   ,wEName
   ,wFxRate
   ,wFxRateDivide
   ,wFxRate_Mth
   ,wFxRateDivide_Mth
   ,wToCurrCode
   ,wCurrCodeAvailable INTO #sCurrLst
FROM dbo.fnGetCurrList_All('', 'HKD', '', '');

CREATE TABLE #sRtn (
		wYearMth							VARCHAR(6),
		wHighestCreditSetAmountHKD			NUMERIC(18,4),
		wHighestCreditUseAmountHKD			NUMERIC(18,4),
		wMonthEndCreditAmountHKD			NUMERIC(18,4),
		wMonthEndExpiredMarkerAmountHKD		NUMERIC(18,4),
		wMonthEndNonExpiredMarkerAmountHKD	NUMERIC(18,4),
		wReturnMarkerAmountHKD				NUMERIC(18,4),
		wCashReturnMarkerAmountHKD			NUMERIC(18,4),
		wExpiredCount						INT,
		wRollingAndCreditRatio				NUMERIC(18,4)
)

DECLARE 
	@sNowDateTime DATETIME2,
	@sCurDateTime DATETIME2,
	@sCurYearMth VARCHAR(6),
	@sRuningIndex INT = 1,
	@sTotalMth INT = 6,
	@sCreditTranRuningIndex INT = 1,
	@sCreditTranCount INT,
	@sMonthStartDate DATE,
	@sMonthEndDate DATE,
	@sMonthStartDateTime DATETIME2,
	@sMonthEndDateTime DATETIME2

SET @sNowDateTime = '2015-10-30';
SET @sCurDateTime = '2015-10-30';
SET @sCurYearMth = '201510'

SELECT
	@sMonthStartDate = msp.wStartDate
   ,@sMonthEndDate = msp.wEndDate
   ,@sMonthStartDateTime = msp.wStartDateTime
   ,@sMonthEndDateTime = msp.wEndDateTime
FROM mSettlePeriod msp
WHERE msp.wCompNo = 95
AND msp.wCageCodeIn = '9500000001'
AND msp.wYear + msp.wMonth = @sCurYearMth

WHILE @sRuningIndex <= @sTotalMth BEGIN
INSERT INTO #sRtn (wYearMth,
wHighestCreditSetAmountHKD,
wHighestCreditUseAmountHKD,
wMonthEndCreditAmountHKD,
wMonthEndExpiredMarkerAmountHKD,
wMonthEndNonExpiredMarkerAmountHKD,
wReturnMarkerAmountHKD,
wCashReturnMarkerAmountHKD,
wExpiredCount,
wRollingAndCreditRatio)
	SELECT
		@sCurYearMth
	   ,0
	   ,0
	   ,0
	   ,0
	   ,0
	   ,0
	   ,0
	   ,0
	   ,0
---------------------------------------------------------------------
--最高批額
;WITH cteTempCreditTran AS
(
	SELECT ROW_NUMBER() OVER (PARTITION BY ect.wAgentCodeIn, ect.wCurrCode ORDER BY ect.wCurDateTime DESC) AS wRowOrder, 
		ect.RowID,
		ect.wAgentCodeIn,
		ect.wCurDateTime,
		ect.wCurrCode,
		ect.wCreditCapitalAmt
	FROM dbo.eCreditTran ect
	WHERE ect.wAgentCodeIn = @pAgentCodeIn
	AND ect.wCurDateTime < @sMonthStartDateTime
), cteLastMonthCreditTran AS
(
	SELECT 
		SUM(ct.wCreditCapitalAmt * curr.wFxRate) AS wMonthEndCreditAmountHKD
	FROM cteTempCreditTran ct
	LEFT JOIN #sCurrLst curr ON curr.wCurrCode = ct.wCurrCode
	WHERE ct.wRowOrder = 1	
)
UPDATE #sRtn
SET
	wHighestCreditSetAmountHKD = lmct.wMonthEndCreditAmountHKD
FROM cteLastMonthCreditTran lmct
WHERE wYearMth = @sCurYearMth

SELECT @sCreditTranCount = COUNT(RowID) FROM eCreditTran ect where ect.wAgentCodeIn = @pAgentCodeIn AND ect.wCurDateTime BETWEEN @sMonthStartDateTime AND @sMonthEndDateTime

IF (@sCreditTranCount > 0)
BEGIN
	WHILE @sCreditTranRuningIndex <= @sCreditTranCount
	BEGIN
		;WITH cteTempCreditTran AS
		(
			SELECT ROW_NUMBER() OVER (ORDER BY ect.wCurDateTime DESC) AS wRowOrder, 
				ect.RowID,
				ect.wAgentCodeIn,
				ect.wCurDateTime,
				ect.wCurrCode,
				ect.wCreditCapitalAmt
			FROM dbo.eCreditTran ect
			WHERE ect.wAgentCodeIn = @pAgentCodeIn
			AND ect.wCurDateTime BETWEEN @sMonthStartDateTime AND @sMonthEndDateTime
		), cteCreditTranSum AS
		(
			SELECT 
				SUM(ct.wCreditCapitalAmt * curr.wFxRate) AS wCreditSetAmountHKD
			FROM cteTempCreditTran ct
			LEFT JOIN #sCurrLst curr ON curr.wCurrCode = ct.wCurrCode
			WHERE ct.wRowOrder = @sCreditTranRuningIndex	
		)
		UPDATE #sRtn
		SET
			wHighestCreditSetAmountHKD = lmct.wCreditSetAmountHKD
		FROM cteCreditTranSum lmct
		WHERE wYearMth = @sCurYearMth AND (lmct.wCreditSetAmountHKD > #sRtn.wHighestCreditSetAmountHKD OR #sRtn.wHighestCreditSetAmountHKD IS NULL)

		SET @sCreditTranRuningIndex = @sCreditTranRuningIndex + 1
	END
END
------------------------------------------------------------------
-- 本月 最後一天批額
;WITH cteTempCreditTran AS
(
	SELECT ROW_NUMBER() OVER (PARTITION BY ect.wAgentCodeIn, ect.wCurrCode ORDER BY ect.wCurDateTime DESC) AS wRowOrder, 
		ect.RowID,
		ect.wAgentCodeIn,
		ect.wCurDateTime,
		ect.wCurrCode,
		ect.wCreditCapitalAmt
	FROM dbo.eCreditTran ect
	LEFT JOIN dbo.eCreditTranPreset ectp ON ect.RowID = ectp.wCreditTranRefRID
	WHERE ect.wAgentCodeIn = @pAgentCodeIn
	AND ect.wCurDateTime < @sMonthEndDateTime
	AND ectp.wCreditTranRefRID IS NULL
	AND ectp.wCreditPresetEndRID IS NULL
), cteLastDayCreditTran AS
(
	SELECT 
		SUM(ct.wCreditCapitalAmt * curr.wFxRate) AS wMonthEndCreditAmountHKD
	FROM cteTempCreditTran ct
	LEFT JOIN #sCurrLst curr ON curr.wCurrCode = ct.wCurrCode
	WHERE ct.wRowOrder = 1	
)
UPDATE #sRtn
SET
	wMonthEndCreditAmountHKD = ldct.wMonthEndCreditAmountHKD
FROM cteLastDayCreditTran ldct
WHERE wYearMth = @sCurYearMth

------------------------------------------------------------------
-- 本月 本戶+下線 過期額&未過期額
UPDATE #sRtn
SET
	wMonthEndExpiredMarkerAmountHKD = wTTLOutstanding_CAP_OD + wTTLOutstanding_MTH_OD + wTTLOutstanding_MASTER_OD + wTTLOutstanding_CREDIT_OD + wTTLOutstanding_CH_OD + wTTLOutstanding_IOU_OD + wTTLOutstanding_CIO_OD + wTTLOutstanding_F_OD + wTTLOutstanding_Y_OD + wOutstanding_CH_OD,
	wMonthEndNonExpiredMarkerAmountHKD = wTTLOutstanding_CAP_N + wTTLOutstanding_MTH_N + wTTLOutstanding_MASTER_N + wTTLOutstanding_CREDIT_N + wTTLOutstanding_IOU_N + wTTLOutstanding_CH_N + wTTLOutstanding_CIO_N + wTTLOutstanding_F_N + wTTLOutstanding_Y_N + wOutstanding_CH_N
FROM dbo.mAgentCredit ac
WHERE (FORMAT(@sNowDateTime, 'yyyyMM') = @sCurYearMth OR ac.wDate = @sMonthEndDate)
AND ((FORMAT(@sNowDateTime, 'yyyyMM') = @sCurYearMth AND ac.wType = 'LIVE') OR (FORMAT(@sNowDateTime, 'yyyyMM') != @sCurYearMth AND ac.wType = 'DATE'))
AND ac.wAgentCodeIn = @pAgentCodeIn
AND (FORMAT(@sNowDateTime, 'yyyyMM') = @sCurYearMth OR #sRtn.wYearMth = FORMAT(ac.wDate, 'yyyyMM'));
------------------------------------------------------------------
-- 本月的現金回M數
;WITH cteAllIOUTran
AS (
	SELECT wAmountHKD,
		wPeriodCodeIn,
		wAgentCodeIn,
		wReturnType,
		wTranType
	FROM dbo.eIOUTran AS eit
	
	UNION ALL
	
	SELECT wAmountHKD,
		wPeriodCodeIn,
		wAgentCodeIn,
		wReturnType,
		wTranType
	FROM arch.vwIOUTran AS vit
	),
cteAllSpecialIOUTran
AS (
	SELECT RowID,
		wAmountHKD,
		wPeriodCodeIn,
		wAgentCodeIn,
		wTranType,
		wReturnType
	FROM dbo.eSpecialIOUTran AS esit
	
	UNION ALL
	
	SELECT RowID,
		wAmountHKD,
		wPeriodCodeIn,
		wAgentCodeIn,
		wTranType,
		wReturnType
	FROM arch.vwSpecialIOUTran AS vsit
	),
cteReturnM
AS (
	SELECT wType = 'IOU',
		wYearMth = (msp.wYear + msp.wMonth),
		wAmountHKD = SUM(ISNULL(IOUT.wAmountHKD, 0)),
		wCashRtnAmountHKD = SUM(CASE WHEN (IOUT.wReturnType = 'C') THEN ISNULL(IOUT.wAmountHKD, 0) ELSE 0 END) 
	FROM cteAllIOUTran IOUT
	INNER JOIN dbo.mSettlePeriod msp
		ON msp.wPeriodCodeIn = IOUT.wPeriodCodeIn
	WHERE --ISNULL(IOUT.wBPlayRefNo, '') = '' AND  -- A + B Remark by mark 2017-03-09 
		--IOUT.wReturnType = 'C' AND
		IOUT.wTranType IN ('SR', 'IR', 'CIR')
		AND IOUT.wAgentCodeIn = @pAgentCodeIn
		AND (msp.wYear + msp.wMonth) = @sCurYearMth
	GROUP BY (msp.wYear + msp.wMonth)
	
	UNION
	
	SELECT wType = 'SIOU',
		wYearMth = (msp.wYear + msp.wMonth),
		wAmountHKD = SUM(ISNULL(SOUT.wAmountHKD, 0)),
		wCashRtnAmountHKD = SUM(CASE WHEN (SOUT.wReturnType = 'C') THEN ISNULL(SOUT.wAmountHKD, 0) ELSE 0 END) 
	FROM cteAllSpecialIOUTran SOUT
	INNER JOIN dbo.mSettlePeriod msp
		ON msp.wPeriodCodeIn = SOUT.wPeriodCodeIn
	WHERE SOUT.wTranType IN ('SR', 'IR', 'CIR', 'TSR', 'CWR')
		--AND SOUT.wReturnType = 'C'
		AND SOUT.wAgentCodeIn = @pAgentCodeIn
		AND (msp.wYear + msp.wMonth) = @sCurYearMth
	GROUP BY (msp.wYear + msp.wMonth)
	),
cteReturnMSum
AS (
	SELECT u.wYearMth,
		SUM(CASE WHEN u.wType = 'IOU' OR dbo.fnSHRInterfaceOn(@pAgentCodeIn) = 'Y' THEN u.wAmountHKD ELSE 0 END) AS wAmountHKD,
		SUM(CASE WHEN u.wType = 'IOU' OR dbo.fnSHRInterfaceOn(@pAgentCodeIn) = 'Y' THEN u.wCashRtnAmountHKD ELSE 0 END) AS wCashRtnAmountHKD
	FROM cteReturnM u
	GROUP BY u.wYearMth
	)
UPDATE #sRtn
SET #sRtn.wReturnMarkerAmountHKD = ec.wAmountHKD,
	#sRtn.wCashReturnMarkerAmountHKD = ec.wCashRtnAmountHKD
FROM cteReturnMSum ec
WHERE #sRtn.wYearMth = ec.wYearMth

------------------------------------------------------------------
-- 本月過期次數
;
WITH cteAllIOUTran
AS
(SELECT
		wRefNo
	   ,wBPlayRefNo
	FROM dbo.eIOUTran AS eit
	UNION ALL
	SELECT
		wRefNo
	   ,wBPlayRefNo
	FROM arch.vwIOUTran AS vit),
cteIOUTran
AS
(SELECT DISTINCT
		cait.wRefNo
	FROM cteAllIOUTran cait
	WHERE ISNULL(cait.wBPlayRefNo, '') = ''),
cteExpireCount
AS
(SELECT
		wYearMth = CONVERT(VARCHAR(4), DATEPART(yyyy, miou.wCurDateTime)) + RIGHT('00' + CONVERT(VARCHAR(2), DATEPART(mm, miou.wCurDateTime)), 2)
	   ,wExpiredCount = SUM(CASE
			WHEN miou.wOverdue = 'Y' THEN 1
			ELSE 0
		END)
	FROM dbo.mAgentIOU miou
	INNER JOIN cteIOUTran ciou
		ON ciou.wRefNo = miou.wRefNo
	INNER JOIN dbo.mAgentLevel AL
		ON miou.wAgentCodeIn = AL.wAgentCodeIn
		AND AL.wLvlAgentCodeIn = @pAgentCodeIn
		AND AL.wExpireYearMth = ''
	WHERE miou.wCheckOutDateTime IS NOT NULL
	AND @sCurYearMth = CONVERT(VARCHAR(4), DATEPART(yyyy, miou.wCurDateTime)) + RIGHT('00' + CONVERT(VARCHAR(2), DATEPART(mm, miou.wCurDateTime)), 2)
	GROUP BY CONVERT(VARCHAR(4), DATEPART(yyyy, miou.wCurDateTime)) + RIGHT('00' + CONVERT(VARCHAR(2), DATEPART(mm, miou.wCurDateTime)), 2)
	HAVING SUM(CASE
		WHEN miou.wOverdue = 'Y' THEN 1
		ELSE 0
	END) > 0)
UPDATE #sRtn
SET #sRtn.wExpiredCount = ec.wExpiredCount
FROM cteExpireCount ec
WHERE #sRtn.wYearMth = ec.wYearMth

--Set Previous Month
SET @sCurDateTime = DATEADD(MONTH, -1, @sCurDateTime)
SET @sCurYearMth = FORMAT(@sCurDateTime, 'yyyyMM');
SET @sCreditTranRuningIndex = 1;

SELECT
	@sMonthStartDate = msp.wStartDate
   ,@sMonthEndDate = msp.wEndDate
   ,@sMonthStartDateTime = msp.wStartDateTime
   ,@sMonthEndDateTime = msp.wEndDateTime
FROM mSettlePeriod msp
WHERE msp.wCompNo = 95
AND msp.wCageCodeIn = '9500000001'
AND msp.wYear + msp.wMonth = @sCurYearMth
SET @sRuningIndex = @sRuningIndex + 1
END

SELECT
	wYearMth
   ,wHighestCreditSetAmountHKD
   ,wHighestCreditUseAmountHKD
   ,wMonthEndCreditAmountHKD
   ,wMonthEndExpiredMarkerAmountHKD
   ,wMonthEndNonExpiredMarkerAmountHKD
   ,wReturnMarkerAmountHKD
   ,wCashReturnMarkerAmountHKD
   ,wExpiredCount
   ,wRollingAndCreditRatio
FROM #sRtn

END;

GO

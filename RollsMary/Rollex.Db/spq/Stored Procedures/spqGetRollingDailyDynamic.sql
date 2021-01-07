CREATE PROCEDURE [spq].[spqGetRollingDailyDynamic] (
	@pDate AS DATETIME,
	@pExcludeAgentUpLv AS NVARCHAR(500),
	@pLineGrp nvarchar(10) = ''
	/*
		exec spqGetRollingDailyDynamic '2013-01-28', '', ''
		exec spqGetRollingDailyDynamic '2012-01-12', '', ''
		exec spqGetRollingDailyDynamic '2013-02-07', '', ''
		exec spqGetRollingDailyDynamic '2012-02-22', '', ''
		exec spqGetRollingDailyDynamic '2013-02-06', '', ''
		exec spqGetRollingDailyDynamic '2013-01-01', '', ''
		exec spqGetRollingDailyDynamic '2012-02-07', '', ''
		exec spqGetRollingDailyDynamic '2014-2-9 16:47:31', '', ''
		exec [spq].[spqGetRollingDailyDynamic]  '2014-5-27', '', ''
	*/
	)
AS
BEGIN
	SET NOCOUNT ON

	SELECT @pDate = DATEADD(dd, 0, DATEDIFF(dd, 0, @pDate))
		--SELECT * FROM mSettlePeriod WHERE @pDate BETWEEN wStartDate AND wEndDate
		;

	WITH cteRoll
	AS (
		SELECT 
			rtd.wCompNo,
			rtd.wCageCodeIn,
			mc.wLocationGrp,
			CASE WHEN mc.wCurrCode != mc.wCurrCodeAvailable THEN rt.wCurrCode ELSE mc.wCurrCode END AS wCurrCode,
			rt.wFxRate,
			a.wAgentCodeIn,
			a.wAgentCode,
			a.wCName,
			a.wTelSMS_Roll,
			a.wCreateDate,
			a.wAgentCode_Display,
			rtd.wDate,
			rtd.wRolling * ISNULL(rtd.wFxRateChip,1) AS wRolling
		FROM eRollTran rt WITH (NOLOCK)
		INNER JOIN eRollTranDtl rtd WITH (NOLOCK)
			ON rt.wTranNo = rtd.wTranNo
		INNER JOIN mSettlePeriod sp
			ON sp.wCompNo = rtd.wCompNo AND sp.wCageCodeIn = rtd.wCageCodeIn
				AND rtd.wPeriodCodeIn = sp.wPeriodCodeIn
				AND @pDate BETWEEN sp.wStartDate AND sp.wEndDate
		INNER JOIN mAgent a WITH (NOLOCK)
			ON rt.wAgentCodeIn = a.wAgentCodeIn
		INNER JOIN dbo.mCompany mc ON rt.wCompNo = mc.wCompNo
		--月合計
		--LEFT JOIN
		--	(
		--	SELECT
		--		rtA.wAgentCodeIn,
		--		SUM(rtdA.wRolling) AS wMonthlyTotal
		--	FROM
		--		eRollTranDtl rtdA
		--	INNER JOIN
		--		eRollTran rtA ON rtdA.wTranNo=rtA.wTranNo
		--	INNER JOIN
		--		mSettlePeriod sp ON rtdA.wDate BETWEEN sp.wStartDate AND sp.wEndDate
		--	WHERE
		--		@pDate BETWEEN sp.wStartDate AND sp.wEndDate
		--	GROUP BY
		--		rtA.wAgentCodeIn
		--	) AS rtdMth ON rtdMth.wAgentCodeIn = rt.wAgentCodeIn
		WHERE rtd.wDate <= @pDate
			AND (
				a.wLineGrp = @pLineGrp
				OR (@pLineGrp = '')
				)
			AND ISNULL(rt.wShowType,'') in ('','BX')
		--AND
		--	NOT EXISTS (SELECT 1 FROM mAgentLevel WHERE ISNULL(wExpireYearMth,'') = '' AND wLvlAgentCodeIn=a.wAgentCodeIn)

		)
	SELECT ROW_NUMBER() OVER (
			ORDER BY wAgentCodeIn,
				wCompNo,
				wCageCodeIn
			) AS RowID,
		'Y' AS wIsSelected,
		wCompNo,
		wCageCodeIn,
		wAgentCodeIn,
		wAgentCode,
		wCName,
		wTelSMS_Roll,
		wCreateDate,
		wAgentCode_Display,
		wCurrCode,
		SUM(CASE WHEN wLocationGrp = 'mac01' THEN wRolling   ELSE  wRolling * wFxRate END) AS wMthlyTotal,
		--SUM(wRolling * wFxRate) AS wMthlyTotal,
		--SUM(CASE WHEN wDate = @pDate THEN wRolling * wFxRate ELSE 0 END) AS wDailyTotal,
		SUM(CASE WHEN wDate = @pDate THEN CASE WHEN wLocationGrp = 'mac01' THEN wRolling ELSE  wRolling * wFxRate END ELSE 0 END) AS wDailyTotal,
		SUM(CASE WHEN wDate = @pDate THEN wRolling  ELSE 0 END) AS wCompRolling
	FROM cteRoll ctRt
	GROUP BY wCompNo,
		wCageCodeIn,
		wAgentCodeIn,
		wAgentCode,
		wCName,
		wTelSMS_Roll,
		wCreateDate,
		wAgentCode_Display, --, rtdMth.wMonthlyTotal
		wCurrCode
	HAVING SUM(wRolling) > 0
	ORDER BY wAgentCode
END
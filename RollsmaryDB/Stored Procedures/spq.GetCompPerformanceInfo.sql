SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [spq].[GetCompPerformanceInfo](
	@pYearMth varchar(6) --Report Period
)
AS
BEGIN
	SET NOCOUNT ON;
	--EXEC [spq].[GetCompPerformanceInfo] '201510'

	DECLARE @sReturn table(
		wRowNum int,
		wRollTableCompNo int,
		wRollTableAmt numeric(18,4), 
		wRollTablePercent numeric(10, 2),
		wRoll_CCompNo int, 
		wRoll_CAmt numeric(18,4), 
		wRoll_CPercent numeric(10, 2),
		wDailyInPlaceTimeCompNo int, 
		wDailyInPlaceTimeAmt numeric(10, 2), 
		wDailyInPlaceTimePercent numeric(10, 2),
		wAvgWorkingHourCompNo int, 
		wAvgWorkingHourAmt numeric(10, 2), 
		wAvgWorkingHourPercent numeric(10, 2),
		wAgentCntCompNo int, 
		wAgentCntAmt int, 
		wAgentCntPercent numeric(10, 2),
		wRollTranCntCompNo int, 
		wRollTranCntAmt int, 
		wRollTranCntPercent numeric(10, 2),
		wWinLossCompNo int, 
		wWinLossAmt numeric(18,4), 
		wWinLossPercent numeric(10, 2),
		wRollCNYCompNo int, 
		wRollCNYAmt numeric(18,4), 
		wRollCNYPercent numeric(10, 2),
		wAgentCntCNYCompNo int, 
		wAgentCntCNYAmt int, 
		wAgentCntCNYPercent numeric(10, 2),
		wRollTranCntCNYCompNo int, 
		wRollTranCntCNYAmt int, 
		wRollTranCntCNYPercent numeric(10, 2),
		wBookingCntCompNo int, 
		wBookingCntAmt int, 
		wBookingCntPercent numeric(10, 2)
	)

	--DBML RETURN
	--SELECT * FROM @sReturn
	--RETURN
	--

	CREATE TABLE #tempPerformanceInfo(
		wCompNo int,
		wRollTableAmt numeric(18, 4),
		wRollTableAmtPercent numeric(10, 2),
		wRoll_C numeric(18, 4),
		wRoll_C_Percent numeric(10, 2),
		wDailyInPlaceTime numeric(10, 2),
		wDailyInPlaceTimePercent numeric(10, 2),
		wAvgWorkingHour numeric(10, 2),
		wAvgWorkingHourPercent numeric(10, 2),
		wAgentCnt int,
		wAgentCntPercent numeric(10, 2),
		wRollTranCnt int,
		wRollTranCntPercent numeric(10, 2),
		wWinLoss numeric(18, 4),
		wWinLossPercent numeric(10, 2),
		wRollCNY numeric(18, 4),
		wRollCNYPercent numeric(10, 2),
		wAgentCntCNY int,
		wAgentCntCNYPercent numeric(10, 2),
		wRollTranCntCNY int,
		wRollTranCntCNYPercent numeric(10, 2),
		wBookingCnt int,
		wBookingCntPercent numeric(10, 2)
	)
	CREATE TABLE #tempwRollTableAmtRank(
		wRowNum int,
		wCompNo int,
		wValue numeric(18, 4),
		wPercent numeric(10, 2)
	)
	CREATE TABLE #tempwRoll_CRank(
		wRowNum int,
		wCompNo int,
		wValue numeric(18, 4),
		wPercent numeric(10, 2)
	)
	CREATE TABLE #tempwDailyInPlaceTimeRank(
		wRowNum int,
		wCompNo int,
		wValue numeric(10, 2),
		wPercent numeric(10, 2)
	)
	CREATE TABLE #tempwAvgWorkingHourRank(
		wRowNum int,
		wCompNo int,
		wValue numeric(10, 2),
		wPercent numeric(10, 2)
	)
	CREATE TABLE #tempwAgentCntRank(
		wRowNum int,
		wCompNo int,
		wValue int,
		wPercent numeric(10, 2)
	)
	CREATE TABLE #tempwRollTranCntRank(
		wRowNum int,
		wCompNo int,
		wValue int,
		wPercent numeric(10, 2)
	)
	CREATE TABLE #tempwWinLossRank(
		wRowNum int,
		wCompNo int,
		wValue numeric(18, 4),
		wPercent numeric(10, 2)
	)
	CREATE TABLE #tempwRollCNYRank(
		wRowNum int,
		wCompNo int,
		wValue numeric(18, 4),
		wPercent numeric(10, 2)
	)
	CREATE TABLE #tempwAgentCntCNYRank(
		wRowNum int,
		wCompNo int,
		wValue int,
		wPercent numeric(10, 2)
	)
	CREATE TABLE #tempwRollTranCntCNYRank(
		wRowNum int,
		wCompNo int,
		wValue int,
		wPercent numeric(10, 2)
	)
	CREATE TABLE #tempwBookingCntRank(
		wRowNum int,
		wCompNo int,
		wValue int,
		wPercent numeric(10, 2)
	)

	DECLARE @pLastYearMth varchar(6)

	IF(@pYearMth IS NULL)
	BEGIN
		SET @pYearMth = FORMAT(dbo.fnUTC8Now(), 'yyyyMM')
	END

	SET @pLastYearMth = FORMAT(DATEADD(month, -1, convert(date, @pYearMth + '01', 112)), 'yyyyMM')

	;WITH cteCurrMonth AS(
		SELECT
			wCompNo,
			SUM((mcpi.wRoll_C_HKD + mcpi.wRoll_CI_HKD + mcpi.wRoll_I_HKD + mcpi.wRoll_MI_HKD + mcpi.wRoll_S_HKD) / mcpi.wTableCnt) AS wRollTableAmt,
			SUM(mcpi.wRoll_C_HKD) AS wRoll_C,
			SUM(mcpi.wInPlaceTime) / DAY(dbo.fnUTC8Now()) wDailyInPlaceTime,
			CASE WHEN SUM(mcpi.wCustWinLossTranCnt) = 0 THEN 0 ELSE SUM(mcpi.wInPlaceTime) / SUM(mcpi.wCustWinLossTranCnt) END AS wAvgWorkingHour,
			SUM(mcpi.wAgentCnt) AS wAgentCnt,
			SUM(mcpi.wRollTranCnt) AS wRollTranCnt,
			CASE WHEN SUM(mcpi.wRoll_C_HKD + mcpi.wRoll_CI_HKD + mcpi.wRoll_I_HKD + mcpi.wRoll_MI_HKD + mcpi.wRoll_S_HKD) = 0 THEN 0
			ELSE SUM(mcpi.wWinLoss) / SUM(mcpi.wRoll_C_HKD + mcpi.wRoll_CI_HKD + mcpi.wRoll_I_HKD + mcpi.wRoll_MI_HKD + mcpi.wRoll_S_HKD) * 100 END AS wWinLoss,
			SUM(CASE WHEN mcpi.wCurrCode = 'CNY' THEN (mcpi.wRoll_C + mcpi.wRoll_CI + mcpi.wRoll_I + mcpi.wRoll_MI + mcpi.wRoll_S) ELSE 0 END) AS wRollCNY,
			SUM(CASE WHEN mcpi.wCurrCode = 'CNY' THEN mcpi.wAgentCnt ELSE 0 END) AS wAgentCntCNY,
			SUM(CASE WHEN mcpi.wCurrCode = 'CNY' THEN mcpi.wRollTranCnt ELSE 0 END) AS wRollTranCntCNY,
			MAX(mcpi.wBookingCnt) AS wBookingCnt
		FROM stg.mCompPerformanceInfo mcpi
		WHERE FORMAT(wDate, 'yyyyMM') = @pYearMth
		GROUP BY wCompNo
	), cteLastMonth AS(
		SELECT
			wCompNo,
			SUM((mcpi.wRoll_C_HKD + mcpi.wRoll_CI_HKD + mcpi.wRoll_I_HKD + mcpi.wRoll_MI_HKD + mcpi.wRoll_S_HKD) / mcpi.wTableCnt) AS wRollTableAmt,
			SUM(mcpi.wRoll_C_HKD) AS wRoll_C,
			SUM(mcpi.wInPlaceTime) / DAY(EOMONTH(DATEADD(MONTH, -1, dbo.fnUTC8Now()))) wDailyInPlaceTime,
			CASE WHEN SUM(mcpi.wCustWinLossTranCnt) = 0 THEN 0 ELSE SUM(mcpi.wInPlaceTime) / SUM(mcpi.wCustWinLossTranCnt) END AS wAvgWorkingHour,
			SUM(mcpi.wAgentCnt) AS wAgentCnt,
			SUM(mcpi.wRollTranCnt) AS wRollTranCnt,
			CASE WHEN SUM(mcpi.wRoll_C_HKD + mcpi.wRoll_CI_HKD + mcpi.wRoll_I_HKD + mcpi.wRoll_MI_HKD + mcpi.wRoll_S_HKD) = 0 THEN 0
			ELSE SUM(mcpi.wWinLoss) / SUM(mcpi.wRoll_C_HKD + mcpi.wRoll_CI_HKD + mcpi.wRoll_I_HKD + mcpi.wRoll_MI_HKD + mcpi.wRoll_S_HKD) * 100 END AS wWinLoss,
			SUM(CASE WHEN mcpi.wCurrCode = 'CNY' THEN (mcpi.wRoll_C + mcpi.wRoll_CI + mcpi.wRoll_I + mcpi.wRoll_MI + mcpi.wRoll_S) ELSE 0 END) AS wRollCNY,
			SUM(CASE WHEN mcpi.wCurrCode = 'CNY' THEN mcpi.wAgentCnt ELSE 0 END) AS wAgentCntCNY,
			SUM(CASE WHEN mcpi.wCurrCode = 'CNY' THEN mcpi.wRollTranCnt ELSE 0 END) AS wRollTranCntCNY,
			MAX(mcpi.wBookingCnt) AS wBookingCnt
		FROM stg.mCompPerformanceInfo mcpi
		WHERE FORMAT(wDate, 'yyyyMM') = @pLastYearMth
		GROUP BY wCompNo
	)
	INSERT INTO #tempPerformanceInfo
	SELECT 
	ccm.wCompNo,
	ccm.wRollTableAmt,
	CASE WHEN clm.wRollTableAmt = 0 OR clm.wRollTableAmt IS NULL 
		THEN CASE WHEN ccm.wRollTableAmt = 0 THEN 0 ELSE 100 END ELSE (ccm.wRollTableAmt - clm.wRollTableAmt) / clm.wRollTableAmt * 100 END AS wRollTableAmtPercent,
	ccm.wRoll_C,
	CASE WHEN clm.wRoll_C = 0 OR clm.wRoll_C IS NULL 
		THEN CASE WHEN ccm.wRoll_C = 0 THEN 0 ELSE 100 END ELSE (ccm.wRoll_C - clm.wRoll_C) / clm.wRoll_C * 100 END AS wRoll_C_Percent,
	ccm.wDailyInPlaceTime,
	CASE WHEN clm.wDailyInPlaceTime = 0 OR clm.wDailyInPlaceTime IS NULL 
		THEN CASE WHEN ccm.wDailyInPlaceTime = 0 THEN 0 ELSE 100 END ELSE (ccm.wDailyInPlaceTime - clm.wDailyInPlaceTime) / clm.wDailyInPlaceTime * 100 END AS wDailyInPlaceTimePercent,
	ccm.wAvgWorkingHour,
	CASE WHEN clm.wAvgWorkingHour = 0 OR clm.wAvgWorkingHour IS NULL 
		THEN CASE WHEN ccm.wAvgWorkingHour = 0 THEN 0 ELSE 100 END ELSE (ccm.wAvgWorkingHour - clm.wAvgWorkingHour) / clm.wAvgWorkingHour * 100 END AS wAvgWorkingHourPercent,
	ccm.wAgentCnt,
	CASE WHEN clm.wAgentCnt = 0 OR clm.wAgentCnt IS NULL 
		THEN CASE WHEN ccm.wAgentCnt = 0 THEN 0 ELSE 100 END ELSE (ccm.wAgentCnt - clm.wAgentCnt) / clm.wAgentCnt * 100 END AS wAgentCntPercent,
	ccm.wRollTranCnt,
	CASE WHEN clm.wRollTranCnt = 0 OR clm.wRollTranCnt IS NULL 
		THEN CASE WHEN ccm.wRollTranCnt = 0 THEN 0 ELSE 100 END ELSE (ccm.wRollTranCnt - clm.wRollTranCnt) / clm.wRollTranCnt * 100 END AS wRollTranCntPercent,
	ccm.wWinLoss,
	CASE WHEN clm.wWinLoss = 0 OR clm.wWinLoss IS NULL 
		THEN CASE WHEN ccm.wWinLoss = 0 THEN 0 ELSE 100 END ELSE ccm.wWinLoss - clm.wWinLoss END AS wWinLossPercent,
	ccm.wRollCNY,
	CASE WHEN clm.wRollCNY = 0 OR clm.wRollCNY IS NULL 
		THEN CASE WHEN ccm.wRollCNY = 0 THEN 0 ELSE 100 END ELSE (ccm.wRollCNY - clm.wRollCNY) / clm.wRollCNY * 100 END AS wRollCNYPercent,
	ccm.wAgentCntCNY,
	CASE WHEN clm.wAgentCntCNY = 0 OR clm.wAgentCntCNY IS NULL 
		THEN CASE WHEN ccm.wAgentCntCNY = 0 THEN 0 ELSE 100 END ELSE (ccm.wAgentCntCNY - clm.wAgentCntCNY) / clm.wAgentCntCNY * 100 END AS wAgentCntCNYPercent,
	ccm.wRollTranCntCNY,
	CASE WHEN clm.wRollTranCntCNY = 0 OR clm.wRollTranCntCNY IS NULL 
		THEN CASE WHEN ccm.wRollTranCntCNY = 0 THEN 0 ELSE 100 END ELSE (ccm.wRollTranCntCNY - clm.wRollTranCntCNY) / clm.wRollTranCntCNY * 100 END AS wRollTranCntCNYPercent,
	ccm.wBookingCnt,
	CASE WHEN clm.wBookingCnt = 0 OR clm.wBookingCnt IS NULL 
		THEN CASE WHEN ccm.wBookingCnt = 0 THEN 0 ELSE 100 END ELSE (ccm.wBookingCnt - clm.wBookingCnt) / clm.wBookingCnt * 100 END AS wBookingCntPercent
	FROM cteCurrMonth ccm
	LEFT JOIN cteLastMonth clm ON ccm.wCompNo = clm.wCompNo

	INSERT INTO #tempwRollTableAmtRank
	SELECT ROW_NUMBER() OVER(ORDER BY wRollTableAmt DESC) AS RowNum, wCompNo, wRollTableAmt, wRollTableAmtPercent 
	FROM #tempPerformanceInfo
	ORDER BY wRollTableAmt DESC

	INSERT INTO #tempwRoll_CRank
	SELECT ROW_NUMBER() OVER(ORDER BY wRoll_C DESC) AS RowNum, wCompNo, wRoll_C, wRoll_C_Percent 
	FROM #tempPerformanceInfo
	ORDER BY wRoll_C DESC

	INSERT INTO #tempwDailyInPlaceTimeRank
	SELECT ROW_NUMBER() OVER(ORDER BY wDailyInPlaceTime DESC) AS RowNum, wCompNo, wDailyInPlaceTime, wDailyInPlaceTimePercent
	FROM #tempPerformanceInfo
	ORDER BY wDailyInPlaceTime DESC

	INSERT INTO #tempwAvgWorkingHourRank
	SELECT ROW_NUMBER() OVER(ORDER BY wAvgWorkingHour DESC) AS RowNum, wCompNo, wAvgWorkingHour, wAvgWorkingHourPercent
	FROM #tempPerformanceInfo
	ORDER BY wAvgWorkingHour DESC

	INSERT INTO #tempwAgentCntRank
	SELECT ROW_NUMBER() OVER(ORDER BY wAgentCnt DESC) AS RowNum, wCompNo, wAgentCnt, wAgentCntPercent
	FROM #tempPerformanceInfo
	ORDER BY wAgentCnt DESC

	INSERT INTO #tempwRollTranCntRank
	SELECT ROW_NUMBER() OVER(ORDER BY wRollTranCnt DESC) AS RowNum, wCompNo, wRollTranCnt, wRollTranCntPercent
	FROM #tempPerformanceInfo
	ORDER BY wRollTranCnt DESC

	INSERT INTO #tempwWinLossRank
	SELECT ROW_NUMBER() OVER(ORDER BY wWinLoss DESC) AS RowNum, wCompNo, wWinLoss, wWinLossPercent
	FROM #tempPerformanceInfo
	ORDER BY wWinLoss DESC

	INSERT INTO #tempwRollCNYRank
	SELECT ROW_NUMBER() OVER(ORDER BY wRollCNY DESC) AS RowNum, wCompNo, wRollCNY, wRollCNYPercent
	FROM #tempPerformanceInfo
	ORDER BY wRollCNY DESC

	INSERT INTO #tempwAgentCntCNYRank
	SELECT ROW_NUMBER() OVER(ORDER BY wAgentCntCNY DESC) AS RowNum, wCompNo, wAgentCntCNY, wAgentCntCNYPercent
	FROM #tempPerformanceInfo
	ORDER BY wAgentCntCNY DESC

	INSERT INTO #tempwRollTranCntCNYRank
	SELECT ROW_NUMBER() OVER(ORDER BY wRollTranCntCNY DESC) AS RowNum, wCompNo, wRollTranCntCNY, wRollTranCntCNYPercent 
	FROM #tempPerformanceInfo
	ORDER BY wRollTranCntCNY DESC

	INSERT INTO  #tempwBookingCntRank
	SELECT ROW_NUMBER() OVER(ORDER BY wBookingCnt DESC) AS RowNum, wCompNo, wBookingCnt, wBookingCntPercent
	FROM #tempPerformanceInfo
	ORDER BY wBookingCnt DESC

	INSERT INTO @sReturn
	SELECT trtar.wRowNum, trtar.wCompNo, trtar.wValue AS wRollTableAmt, trtar.wPercent,
	trcr.wCompNo, trcr.wValue AS wRoll_C, trcr.wPercent,
	tdipr.wCompNo, tdipr.wValue AS wDailyInPlaceTime, tdipr.wPercent,
	tawhr.wCompNo, tawhr.wValue AS wAvgWorkingHour, tawhr.wPercent,
	tacr.wCompNo, tacr.wValue AS wAgentCnt, tacr.wPercent,
	trtcr.wCompNo, trtcr.wValue AS wRollTranCnt, trtcr.wPercent,
	twlr.wCompNo, twlr.wValue AS wWinLoss, twlr.wPercent,
	trcnyr.wCompNo, trcnyr.wValue AS wRollCNY, trcnyr.wPercent,
	taccnyr.wCompNo, taccnyr.wValue AS wAgentCntCNY, taccnyr.wPercent,
	trtccnyr.wCompNo, trtccnyr.wValue AS wRollTranCntCNY, trtccnyr.wPercent,
	tbcr.wCompNo, tbcr.wValue AS wBookingCnt, tbcr.wPercent
	FROM #tempwRollTableAmtRank trtar
	LEFT JOIN #tempwRoll_CRank trcr ON trtar.wRowNum = trcr.wRowNum
	LEFT JOIN #tempwDailyInPlaceTimeRank tdipr ON trtar.wRowNum = tdipr.wRowNum
	LEFT JOIN #tempwAvgWorkingHourRank tawhr ON trtar.wRowNum = tawhr.wRowNum
	LEFT JOIN #tempwAgentCntRank tacr ON trtar.wRowNum = tacr.wRowNum
	LEFT JOIN #tempwRollTranCntRank trtcr ON trtar.wRowNum = trtcr.wRowNum
	LEFT JOIN #tempwWinLossRank twlr ON trtar.wRowNum = twlr.wRowNum
	LEFT JOIN #tempwRollCNYRank trcnyr ON trtar.wRowNum = trcnyr.wRowNum
	LEFT JOIN #tempwAgentCntCNYRank taccnyr ON trtar.wRowNum = taccnyr.wRowNum
	LEFT JOIN #tempwRollTranCntCNYRank trtccnyr ON trtar.wRowNum = trtccnyr.wRowNum
	LEFT JOIN #tempwBookingCntRank tbcr ON trtar.wRowNum = tbcr.wRowNum

	SELECT * FROM @sReturn

	IF OBJECT_ID('tempdb..#tempPerformanceInfo') IS NOT NULL
		DROP TABLE #tempPerformanceInfo;
	IF OBJECT_ID('tempdb..#tempwRollTableAmtRank') IS NOT NULL
		DROP TABLE #tempwRollTableAmtRank;
	IF OBJECT_ID('tempdb..#tempwRoll_CRank') IS NOT NULL
		DROP TABLE #tempwRoll_CRank;
	IF OBJECT_ID('tempdb..#tempwDailyInPlaceTimeRank') IS NOT NULL
		DROP TABLE #tempwDailyInPlaceTimeRank;
	IF OBJECT_ID('tempdb..#tempwAvgWorkingHourRank') IS NOT NULL
		DROP TABLE #tempwAvgWorkingHourRank;
	IF OBJECT_ID('tempdb..#tempwAgentCntRank') IS NOT NULL
		DROP TABLE #tempwAgentCntRank;
	IF OBJECT_ID('tempdb..#tempwRollTranCntRank') IS NOT NULL
		DROP TABLE #tempwRollTranCntRank;
	IF OBJECT_ID('tempdb..#tempwWinLossRank') IS NOT NULL
		DROP TABLE #tempwWinLossRank;
	IF OBJECT_ID('tempdb..#tempwRollCNYRank') IS NOT NULL
		DROP TABLE #tempwRollCNYRank;
	IF OBJECT_ID('tempdb..#tempwAgentCntCNYRank') IS NOT NULL
		DROP TABLE #tempwAgentCntCNYRank;
	IF OBJECT_ID('tempdb..#tempwRollTranCntCNYRank') IS NOT NULL
		DROP TABLE #tempwRollTranCntCNYRank;
	IF OBJECT_ID('tempdb..#tempwBookingCntRank') IS NOT NULL
		DROP TABLE #tempwBookingCntRank;
END

GO

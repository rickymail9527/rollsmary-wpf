SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetEasyBetDailySMSInfo] (
	@pDate DATE
	/*
		exec [spq].[GetEasyBetDailySMSInfo] '2017-08-11'
	*/
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @rtn TABLE
	(
		wType VARCHAR(15),
		wTotWinLoss_Date NUMERIC(18,0),
		wTotWinLoss_Month NUMERIC(18,0),
		wTotRolling_Date NUMERIC(18,0),
		wTotRolling_Month NUMERIC(18,0),
		wBetCnt INT,
		wFundInCnt INT,
		wTotFundInOutAmt_Date NUMERIC(18,0),
		wTotFundInOutAmt_Month NUMERIC(18,0),
		wTotTableCheckOutAmt  NUMERIC(18,0)
	)

	--dbml
	--SELECT * FROM @rtn RETURN;

	CREATE TABLE #sSessionBPlayRatio
	(
		wSessionID BIGINT,
		wBPlayRatio NUMERIC(18,4)
	)

	-------Get Currency Rate--------------------------------------------------
	DECLARE @stmpCurrRate TABLE(
		wCurrCode VARCHAR(3),
		wCName NVARCHAR(30),
		wEName VARCHAR(30),
		wFxRate DECIMAL(18, 6),
		wFxRateDivide DECIMAL(18, 6),
		wFxRate_Mth DECIMAL(18, 6),
		wFxRateDivide_Mth DECIMAL(18, 6),
		wToCurrCode VARCHAR(3),
		wCurrCodeAvailable CHAR(1)
		)
	
	INSERT INTO @stmpCurrRate
	SELECT * FROM [dbo].[fnGetCurrList_All]('', 'HKD', '', '')
	--------------------------------------------------------------------------
	DECLARE @sYearMth VARCHAR(6)

	DECLARE @sUseArch VARCHAR(1)
	SELECT @sUseArch = dbo.fnGetUseArch(@pDate)

	;WITH cteAllTelebetTranInfo_EasyBet AS (
		SELECT wDate, wYearMth
		FROM dbo.eTelebetTranInfo_EasyBet AS ettieb WITH (nolock)
		UNION ALL
		SELECT wDate, wYearMth
		FROM arch.vwTelebetTranInfo_EasyBet AS vttieb WITH (nolock) WHERE @sUseArch = 'Y'
	)
	SELECT TOP 1 @sYearMth = ttib.wYearMth
	FROM cteAllTelebetTranInfo_EasyBet ttib
	where wDate = @pDate

	--Get BPlay Ratio for all related session
	;WITH cteAllBPlayTran AS
	(
		SELECT wRefNo, RowID FROM dbo.eBPlayTran AS ebpt
		UNION ALL
		SELECT wRefNo, RowID FROM arch.vwBPlayTran AS vbpt
	),  cteAllBPlayTranAgent AS 
	(
		SELECT wRatio, wBPlayTranRID FROM dbo.eBPlayTranAgent AS ebpta
		UNION ALL
		SELECT wRatio, wBPlayTranRID FROM arch.vwBPlayTranAgent AS vbpta
	),cteAllTelebetTran AS (
		SELECT RowID, wAgentCodeIn, wSessionID, wRatio FROM dbo.eTelebetTran AS ett WITH (nolock)
		UNION ALL
		SELECT RowID, wAgentCodeIn, wSessionID, wRatio  FROM arch.vwTelebetTran AS vtt WITH (nolock) WHERE @sUseArch = 'Y'
	), cteBPlayRatio AS
	(
		SELECT SUM(bpta.wRatio) AS wRatio, bpta.wBPlayTranRID FROM
		cteAllBPlayTranAgent bpta
		GROUP BY bpta.wBPlayTranRID
	), cteAllTelebetTranDtl AS (
		SELECT RowID, wTelebetTranRid, wBPlayRefNo, wType
		FROM dbo.eTelebetTranDtl AS ettd WITH (nolock)
		UNION ALL
		SELECT RowID, wTelebetTranRid, wBPlayRefNo, wType
		FROM arch.vwTelebetTranDtl AS vttd WITH (nolock)
	), cteAllTelebetTranInfo_EasyBet AS (
		SELECT RowID, wSessionID, wType, wYearMth, wDate, wCompNo, wCageCodeIn
		FROM dbo.eTelebetTranInfo_EasyBet AS ettieb WITH (nolock)
		UNION ALL
		SELECT RowID, wSessionID, wType, wYearMth, wDate, wCompNo, wCageCodeIn
		FROM arch.vwTelebetTranInfo_EasyBet AS vttieb WITH (nolock) WHERE @sUseArch = 'Y'
	), cteTelebetTranDtlBPlay AS (
		SELECT wTelebetTranRid, MAX(wBPlayRefNo) AS wBPlayRefNo
		FROM cteAllTelebetTranDtl ettd
		WHERE ettd.wType = 'FUND_IN' 
		Group by wTelebetTranRid
	)
	INSERT INTO #sSessionBPlayRatio (wSessionID,wBPlayRatio)
	SELECT ettieb.wSessionID, ISNULL(bpta.wRatio, ett.wRatio) AS wBplayRaito
	FROM cteAllTelebetTranInfo_EasyBet ettieb
	INNER JOIN cteAllTelebetTran ett ON ett.wSessionID = ettieb.wSessionID
	INNER JOIN cteTelebetTranDtlBPlay ettd ON ettd.wTelebetTranRid = ett.RowID
	LEFT JOIN cteAllBPlayTran bpt ON bpt.wRefNo = ettd.wBPlayRefNo
	LEFT JOIN cteBPlayRatio bpta ON bpta.wBPlayTranRID = bpt.RowID
	WHERE ettieb.wYearMth = @sYearMth
	AND ettieb.wType = 'DAY_END_SETTLE'
	Group by ettieb.wSessionID, ISNULL(bpta.wRatio, ett.wRatio)

	;WITH cteAllTelebetTranInfo_EasyBet AS (
		SELECT RowID, wSessionID, wType, wDate, wHasFundIn, wHasBet, wCapital, wTableCheckOutAmt, wWithdrawal_Capital, wWithdrawal_Win,
		wWinLoss, wRolling, wYearMth
		FROM dbo.eTelebetTranInfo_EasyBet AS ettieb WITH (nolock)
		UNION ALL
		SELECT RowID, wSessionID, wType, wDate, wHasFundIn, wHasBet, wCapital, wTableCheckOutAmt, wWithdrawal_Capital, wWithdrawal_Win,
		wWinLoss, wRolling, wYearMth
		FROM arch.vwTelebetTranInfo_EasyBet AS vttieb WITH (nolock) WHERE @sUseArch = 'Y'
	), cteAllTelebetTran AS (
		SELECT RowID, wAgentCodeIn, wCurrCode, wSessionID, wRatio, wCustomerRid FROM dbo.eTelebetTran AS ett WITH (nolock)
		UNION ALL
		SELECT RowID, wAgentCodeIn, wCurrCode, wSessionID, wRatio, wCustomerRid FROM arch.vwTelebetTran AS vtt WITH (nolock) WHERE @sUseArch = 'Y'
	), cteDaySum AS
	(
		SELECT ettieb.wDate,
			ettieb.wYearMth,
			--零佔
			SUM(CASE WHEN etbr.wBPlayRatio = 0 THEN ((CASE WHEN (ettieb.wWithdrawal_Capital + ettieb.wWithdrawal_Win) > 0 THEN (ettieb.wCapital - (ettieb.wWithdrawal_Capital + ettieb.wWithdrawal_Win)) ELSE ettieb.wCapital - ettieb.wTableCheckOutAmt END)  * curr.wFxRate / 10000) ELSE 0 END) AS wZeroTotFundInOutAmt_Date,
			SUM(CASE WHEN etbr.wBPlayRatio = 0 THEN (ettieb.wTableCheckOutAmt * curr.wFxRate/ 10000) ELSE 0 END) AS wZeroTotTableCheckOutAmt,
			SUM(CASE WHEN etbr.wBPlayRatio = 0 THEN (ettieb.wWinLoss * curr.wFxRate/ 10000) ELSE 0 END) AS wZeroTotWinLoss_Date,
			SUM(CASE WHEN etbr.wBPlayRatio = 0 THEN (ettieb.wRolling * curr.wFxRate/ 10000) ELSE 0 END) AS wZeroTotRolling_Date,
			COUNT(DISTINCT(CASE WHEN etbr.wBPlayRatio = 0 THEN (CASE WHEN ettieb.wHasBet = 'Y' THEN ett.wCustomerRid END) END)) AS wZeroBetCnt,
			SUM(CASE WHEN etbr.wBPlayRatio = 0 THEN (CASE WHEN ettieb.wHasFundIn = 'Y' THEN 1 ELSE 0 END) ELSE 0 END) AS wZeroFundInCnt,
			--半佔
			SUM(CASE WHEN etbr.wBPlayRatio = 50 THEN ((CASE WHEN (ettieb.wWithdrawal_Capital + ettieb.wWithdrawal_Win) > 0 THEN (ettieb.wCapital - (ettieb.wWithdrawal_Capital + ettieb.wWithdrawal_Win)) ELSE ettieb.wCapital - ettieb.wTableCheckOutAmt END)  * curr.wFxRate / 10000) ELSE 0 END) AS wHalfTotFundInOutAmt_Date,
			SUM(CASE WHEN etbr.wBPlayRatio = 50 THEN (ettieb.wTableCheckOutAmt * curr.wFxRate/ 10000) ELSE 0 END) AS wHalfTotTableCheckOutAmt,
			SUM(CASE WHEN etbr.wBPlayRatio = 50 THEN (ettieb.wWinLoss * curr.wFxRate/ 10000) ELSE 0 END) AS wHalfTotWinLoss_Date,
			SUM(CASE WHEN etbr.wBPlayRatio = 50 THEN (ettieb.wRolling * curr.wFxRate/ 10000) ELSE 0 END) AS wHalfTotRolling_Date,
			COUNT(DISTINCT(CASE WHEN etbr.wBPlayRatio = 50 THEN (CASE WHEN ettieb.wHasBet = 'Y' THEN ett.wCustomerRid END) END)) AS wHalfBetCnt,
			SUM(CASE WHEN etbr.wBPlayRatio = 50 THEN (CASE WHEN ettieb.wHasFundIn = 'Y' THEN 1 ELSE 0 END) ELSE 0 END) AS wHalfFundInCnt,
			--全佔
			SUM(CASE WHEN etbr.wBPlayRatio IN (88,86) THEN ((CASE WHEN (ettieb.wWithdrawal_Capital + ettieb.wWithdrawal_Win) > 0 THEN (ettieb.wCapital - (ettieb.wWithdrawal_Capital + ettieb.wWithdrawal_Win))ELSE ettieb.wCapital - ettieb.wTableCheckOutAmt END)  * curr.wFxRate / 10000) ELSE 0 END) AS wFullTotFundInOutAmt_Date,
			SUM(CASE WHEN etbr.wBPlayRatio IN (88,86)  THEN (ettieb.wTableCheckOutAmt * curr.wFxRate/ 10000) ELSE 0 END) AS wFullTotTableCheckOutAmt,
			SUM(CASE WHEN etbr.wBPlayRatio IN (88,86)  THEN (ettieb.wWinLoss * curr.wFxRate/ 10000) ELSE 0 END) AS wFullTotWinLoss_Date,
			SUM(CASE WHEN etbr.wBPlayRatio IN (88,86)  THEN (ettieb.wRolling * curr.wFxRate/ 10000) ELSE 0 END) AS wFullTotRolling_Date,
			COUNT(DISTINCT(CASE WHEN etbr.wBPlayRatio IN (88,86) THEN (CASE WHEN ettieb.wHasBet = 'Y' THEN ett.wCustomerRid END) END)) AS wFullBetCnt,
			SUM(CASE WHEN etbr.wBPlayRatio IN (88,86) THEN (CASE WHEN ettieb.wHasFundIn = 'Y' THEN 1 ELSE 0 END) ELSE 0 END) AS wFullFundInCnt,
			--All
			SUM((CASE WHEN (ettieb.wWithdrawal_Capital + ettieb.wWithdrawal_Win) > 0 THEN (ettieb.wCapital - (ettieb.wWithdrawal_Capital + ettieb.wWithdrawal_Win)) ELSE ettieb.wCapital - ettieb.wTableCheckOutAmt END)  * curr.wFxRate / 10000) AS wAllTotFundInOutAmt_Date,
			SUM(ettieb.wTableCheckOutAmt * curr.wFxRate/ 10000) AS wAllTotTableCheckOutAmt,
			SUM(ettieb.wWinLoss * curr.wFxRate/ 10000) AS wAllTotWinLoss_Date,
			SUM(ettieb.wRolling * curr.wFxRate/ 10000) AS wAllTotRolling_Date,
			COUNT(distinct (CASE WHEN ettieb.wHasBet = 'Y' THEN ett.wCustomerRid END)) AS wAllBetCnt,
			SUM(CASE WHEN ettieb.wHasFundIn = 'Y' THEN 1 ELSE 0 END) AS wAllFundInCnt
		FROM cteAllTelebetTranInfo_EasyBet ettieb
		INNER JOIN cteAllTelebetTran ett
			ON ett.wSessionID = ettieb.wSessionID
		INNER JOIN @stmpCurrRate curr 
			ON curr.wCurrCode = ett.wCurrCode
		LEFT JOIN #sSessionBPlayRatio etbr
			ON etbr.wSessionID = ettieb.wSessionID
		WHERE ettieb.wDate = @pDate
			AND ettieb.wType = 'DAY_END_SETTLE'
		GROUP BY ettieb.wDate, ettieb.wYearMth
	), cteMonthSum AS
	(
		SELECT ettieb.wYearMth,
			--零佔
			SUM(CASE WHEN etbr.wBPlayRatio = 0 THEN ((CASE WHEN (ettieb.wWithdrawal_Capital + ettieb.wWithdrawal_Win) > 0 THEN (ettieb.wCapital - (ettieb.wWithdrawal_Capital + ettieb.wWithdrawal_Win)) ELSE ettieb.wCapital - ettieb.wTableCheckOutAmt END)  * curr.wFxRate / 10000) ELSE 0 END) AS wZeroTotFundInOutAmt_Month,
			SUM(CASE WHEN etbr.wBPlayRatio = 0 THEN (ettieb.wWinLoss * curr.wFxRate/ 10000) ELSE 0 END) AS wZeroTotWinLoss_Month,
			SUM(CASE WHEN etbr.wBPlayRatio = 0 THEN (ettieb.wRolling * curr.wFxRate/ 10000) ELSE 0 END) AS wZeroTotRolling_Month,
			--半佔
			SUM(CASE WHEN etbr.wBPlayRatio = 50 THEN ((CASE WHEN (ettieb.wWithdrawal_Capital + ettieb.wWithdrawal_Win) > 0 THEN (ettieb.wCapital - (ettieb.wWithdrawal_Capital + ettieb.wWithdrawal_Win)) ELSE ettieb.wCapital - ettieb.wTableCheckOutAmt END)  * curr.wFxRate / 10000) ELSE 0 END) AS wHalfTotFundInOutAmt_Month,
			SUM(CASE WHEN etbr.wBPlayRatio = 50 THEN (ettieb.wWinLoss * curr.wFxRate/ 10000) ELSE 0 END) AS wHalfTotWinLoss_Month,
			SUM(CASE WHEN etbr.wBPlayRatio = 50 THEN (ettieb.wRolling * curr.wFxRate/ 10000) ELSE 0 END) AS wHalfTotRolling_Month,
			--全佔
			SUM(CASE WHEN etbr.wBPlayRatio IN (88,86) THEN ((CASE WHEN (ettieb.wWithdrawal_Capital + ettieb.wWithdrawal_Win) > 0 THEN (ettieb.wCapital - (ettieb.wWithdrawal_Capital + ettieb.wWithdrawal_Win))ELSE ettieb.wCapital - ettieb.wTableCheckOutAmt END)  * curr.wFxRate / 10000) ELSE 0 END) AS wFullTotFundInOutAmt_Month,
			SUM(CASE WHEN etbr.wBPlayRatio IN (88,86) THEN (ettieb.wWinLoss * curr.wFxRate/ 10000) ELSE 0 END) AS wFullTotWinLoss_Month,
			SUM(CASE WHEN etbr.wBPlayRatio IN (88,86) THEN (ettieb.wRolling * curr.wFxRate/ 10000) ELSE 0 END) AS wFullTotRolling_Month,
			--All
			SUM((CASE WHEN (ettieb.wWithdrawal_Capital + ettieb.wWithdrawal_Win) > 0 THEN (ettieb.wCapital - (ettieb.wWithdrawal_Capital + ettieb.wWithdrawal_Win)) ELSE ettieb.wCapital - ettieb.wTableCheckOutAmt END)  * curr.wFxRate / 10000) AS wAllTotFundInOutAmt_Month,
			SUM(ettieb.wWinLoss * curr.wFxRate/ 10000) AS wAllTotWinLoss_Month,
			SUM(ettieb.wRolling * curr.wFxRate/ 10000) AS wAllTotRolling_Month
		FROM cteAllTelebetTranInfo_EasyBet ettieb
		INNER JOIN cteAllTelebetTran ett
			ON ett.wSessionID = ettieb.wSessionID
		INNER JOIN @stmpCurrRate curr 
			ON curr.wCurrCode = ett.wCurrCode
		LEFT JOIN #sSessionBPlayRatio etbr
			ON etbr.wSessionID = ettieb.wSessionID
		WHERE ettieb.wYearMth = @sYearMth
			AND ettieb.wType = 'DAY_END_SETTLE'
		GROUP BY ettieb.wYearMth
	)
	INSERT INTO @rtn
	(
		wType,
		wTotWinLoss_Date,
		wTotWinLoss_Month,
		wTotRolling_Date,
		wTotRolling_Month,
		wBetCnt,
		wFundInCnt,
		wTotFundInOutAmt_Date,
		wTotFundInOutAmt_Month,
		wTotTableCheckOutAmt
	)
	SELECT 
	'ZeroRatio' AS wType,
	ds.wZeroTotWinLoss_Date,
	ms.wZeroTotWinLoss_Month,
	ds.wZeroTotRolling_Date,
	ms.wZeroTotRolling_Month,
	ds.wZeroBetCnt,
	ds.wZeroFundInCnt,
	ds.wZeroTotFundInOutAmt_Date,
	ms.wZeroTotFundInOutAmt_Month,
	ds.wZeroTotTableCheckOutAmt
	FROM cteDaySum ds
	INNER JOIN  cteMonthSum ms ON ms.wYearMth = ds.wYearMth
	UNION
	SELECT 
	'HalfRatio' AS wType,
	ds.wHalfTotWinLoss_Date,
	ms.wHalfTotWinLoss_Month,
	ds.wHalfTotRolling_Date,
	ms.wHalfTotRolling_Month,
	ds.wHalfBetCnt,
	ds.wHalfFundInCnt,
	ds.wHalfTotFundInOutAmt_Date,
	ms.wHalfTotFundInOutAmt_Month,
	ds.wHalfTotTableCheckOutAmt
	FROM cteDaySum ds
	INNER JOIN  cteMonthSum ms ON ms.wYearMth = ds.wYearMth
	UNION
	SELECT 
	'FullRatio' AS wType,
	ds.wFullTotWinLoss_Date,
	ms.wFullTotWinLoss_Month,
	ds.wFullTotRolling_Date,
	ms.wFullTotRolling_Month,
	ds.wFullBetCnt,
	ds.wFullFundInCnt,
	ds.wFullTotFundInOutAmt_Date,
	ms.wFullTotFundInOutAmt_Month,
	ds.wFullTotTableCheckOutAmt
	FROM cteDaySum ds
	INNER JOIN  cteMonthSum ms ON ms.wYearMth = ds.wYearMth
	UNION
	SELECT 
	'ALL' AS wType,
	ds.wAllTotWinLoss_Date,
	ms.wAllTotWinLoss_Month,
	ds.wAllTotRolling_Date,
	ms.wAllTotRolling_Month,
	ds.wAllBetCnt,
	ds.wAllFundInCnt,
	ds.wAllTotFundInOutAmt_Date,
	ms.wAllTotFundInOutAmt_Month,
	ds.wAllTotTableCheckOutAmt
	FROM cteDaySum ds
	INNER JOIN  cteMonthSum ms ON ms.wYearMth = ds.wYearMth

	SELECT * FROM @rtn
END
GO

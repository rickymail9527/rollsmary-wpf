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

	CREATE TABLE #sTelebetInfoList
	(
		wSessionID			BIGINT,
		wRatio				NUMERIC(18,4),
		wDate				DATE,
		wYearMth			VARCHAR(6),
		wCapital			NUMERIC(18,4),
		wTableCheckOutAmt	NUMERIC(18,4),
		wWithdrawal_Capital	NUMERIC(18,4),
		wWithdrawal_Win		NUMERIC(18,4),
		wWinLoss			NUMERIC(18,4),
		wRolling			NUMERIC(18,4),
		wHasBet				INT,
		wHasFundIn			INT,
		wIsCurrPoint		CHAR(1)
	)

	CREATE TABLE #sPlaceShift
	(
		wCompNo				INT,
		wCageCodeIn			VARCHAR(14),		
		wEndDateTime		DATETIME2(7)
	)

	CREATE TABLE #sGameHistShift
	(
		wCompNo				INT,
		wCageCodeIn			VARCHAR(14),
		wType				CHAR(1),
		wStartDateTime		DATETIME2(7),
		wEndDateTime		DATETIME2(7)
	)

	CREATE TABLE #rtnLst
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
		wTotTableCheckOutAmt  NUMERIC(18,0),
		wSeq INT
	)
	--------------------------------------------------------------------------
	-- CHECK Data

	IF (SELECT COUNT(1) FROM dbo.eTelebetTranInfo_EasyBet ttib WHERE wDate = @pDate	AND ttib.wType = 'DAY_END_SETTLE') = 0
	BEGIN
		RAISERROR ('No Records', 16, 1);
	END 

	--------------------------------------------------------------------------
	DECLARE @sYearMth VARCHAR(6)

	SELECT TOP 1 @sYearMth = ttib.wYearMth
	FROM dbo.eTelebetTranInfo_EasyBet ttib
	where 
		wDate = @pDate
		AND ttib.wType = 'DAY_END_SETTLE'

	-- Get 截更時間
	;WITH ctePlaceShift AS (
		SELECT eps.wCompNo, ISNULL(MIN(eps.wEndDateTime), dbo.fnUTC8Now()) AS wEndDateTime
		FROM dbo.ePlaceShift eps
		WHERE 
			eps.wDate = DATEADD(DAY, 1, @pDate)
		GROUP BY
			eps.wCompNo
	)
	INSERT INTO #sPlaceShift ( wCompNo, wCageCodeIn, wEndDateTime )		
	SELECT eps.wCompNo, mc.wCageCodeIn, eps.wEndDateTime FROM ctePlaceShift eps
	INNER JOIN dbo.mCage mc
		ON mc.wCompNo = eps.wCompNo

	-- Get GameHist DateTime Range
	-- Month
	;WITH cteDateRange AS (
		SELECT eps.wCompNo, eps.wDate, ISNULL(MIN(eps.wEndDateTime), dbo.fnUTC8Now()) AS wEndDateTime 
		FROM dbo.ePlaceShift eps
		WHERE 
			eps.wDate BETWEEN DATEADD(DAY, -1, DATEADD(month, DATEDIFF(month, 0, @pDate), 0)) AND DATEADD(DAY, 1, @pDate)
		GROUP BY
			eps.wCompNo, eps.wDate
	),
	cteMinDate AS (
		SELECT c.wCompNo, MIN(c.wEndDateTime) AS wMinDateTime
		FROM cteDateRange c
		GROUP BY c.wCompNo
	),
	cteMaxDate AS (
		SELECT c.wCompNo, MAX(c.wEndDateTime) AS wMaxDateTime
		FROM cteDateRange c
		GROUP BY c.wCompNo
	)
	INSERT INTO #sGameHistShift
	(
	    wCompNo,
	    wCageCodeIn,
	    wType,
	    wStartDateTime,
	    wEndDateTime
	)	
	SELECT 
		mind.wCompNo,
		mc.wCageCodeIn,
		'M',
		mind.wMinDateTime,
        maxd.wMaxDateTime 
	FROM cteMinDate mind
	INNER JOIN cteMaxDate maxd
		ON maxd.wCompNo = mind.wCompNo
	INNER JOIN dbo.mCage mc
		ON mc.wCompNo = mind.wCompNo

	;WITH cteDateRange AS (
		SELECT eps.wCompNo, eps.wDate, ISNULL(MIN(eps.wEndDateTime), dbo.fnUTC8Now()) AS wEndDateTime 
		FROM dbo.ePlaceShift eps
		WHERE 
			eps.wDate BETWEEN @pDate AND DATEADD(DAY, 1, @pDate)
		GROUP BY
			eps.wCompNo, eps.wDate
	),
	cteMinDate AS (
		SELECT c.wCompNo, MIN(c.wEndDateTime) AS wMinDateTime
		FROM cteDateRange c
		GROUP BY c.wCompNo
	),
	cteMaxDate AS (
		SELECT c.wCompNo, MAX(c.wEndDateTime) AS wMaxDateTime
		FROM cteDateRange c
		GROUP BY c.wCompNo
	)
	INSERT INTO #sGameHistShift
	(
	    wCompNo,
	    wCageCodeIn,
	    wType,
	    wStartDateTime,
	    wEndDateTime
	)	
	SELECT 
		mind.wCompNo,
		mc.wCageCodeIn,
		'D',
		mind.wMinDateTime,
        maxd.wMaxDateTime 
	FROM cteMinDate mind
	INNER JOIN cteMaxDate maxd
		ON maxd.wCompNo = mind.wCompNo
	INNER JOIN dbo.mCage mc
		ON mc.wCompNo = mind.wCompNo


	--Get BPlay Ratio for all related session
	;WITH cteBPlayRatio AS
	(
		SELECT cbp.wRefNo, bpta.wRatio FROM dbo.eBPlayTranAgent bpta
		INNER JOIN dbo.eBPlayTran cbp
			ON cbp.RowID = bpta.wBPlayTranRID
			AND cbp.wAgentCodeIn = bpta.wAgentCodeIn
		GROUP BY cbp.wRefNo, bpta.wRatio
	),
	cteTmpTelebetTranRatio AS 
	(
		SELECT wSessionID, wRatio, MAX(wBPlayRefNo) AS wRefNo FROM dbo.eTelebetTran AS ett WITH (nolock)
		INNER JOIN dbo.eTelebetTranDtl AS ettd WITH (nolock)
			ON ettd.wTelebetTranRid = ett.RowID
		GROUP BY wSessionID, wRatio
	),
	cteTelebetRatio AS 
	(
		SELECT ctt.wSessionID, ISNULL(cbr.wRatio, ctt.wRatio) AS wRatio FROM cteTmpTelebetTranRatio ctt
		LEFT JOIN cteBPlayRatio cbr
			ON cbr.wRefNo = ctt.wRefNo
	), 
	cteTelebetTranCheckOut AS 
	(		
		SELECT 
			eebgi.wSessionID 
		FROM telb.eEasyBetGameInfo eebgi
		INNER JOIN #sPlaceShift sps
			ON sps.wCompNo = eebgi.wCompNo
			AND sps.wCageCodeIn = eebgi.wCageCodeIn
		WHERE
			eebgi.wCheckOutDateTime < sps.wEndDateTime
		GROUP BY
			eebgi.wSessionID
	)
	INSERT INTO #sTelebetInfoList
			( wSessionID, wRatio, wDate, wYearMth, wCapital, wTableCheckOutAmt, wWithdrawal_Capital, wWithdrawal_Win, wWinLoss, wRolling, wHasBet, wHasFundIn, wIsCurrPoint )			
	SELECT 
		ettieb.wSessionID, 
		etr.wRatio, 
		ettieb.wDate, 
		ettieb.wYearMth, 
		SUM(ettieb.wCapital) AS wCapital,
		SUM(ettieb.wTableCheckOutAmt) AS wTableCheckOutAmt, 
		SUM(ettieb.wWithdrawal_Capital) AS wWithdrawal_Capital, 
		SUM(ettieb.wWithdrawal_Win) AS wWithdrawal_Win, 
		SUM(ettieb.wWinLoss) AS wWinLoss, 
		SUM(ettieb.wRolling) AS wRolling,
		MAX(CASE WHEN ettieb.wHasBet = 'Y' THEN 1 ELSE 0 END) AS wHasBet,
		MAX(CASE WHEN ettieb.wHasFundIn = 'Y' THEN 1 ELSE 0 END) AS wHasFundIn,
		CASE WHEN cttc.wSessionID IS NULL THEN 'Y' ELSE 'N' END AS wIsCurrPoint
	FROM dbo.eTelebetTranInfo_EasyBet ettieb
	INNER JOIN cteTelebetRatio etr 
		ON etr.wSessionID = ettieb.wSessionID
	LEFT JOIN cteTelebetTranCheckOut cttc
		ON cttc.wSessionID = ettieb.wSessionID
	WHERE 
		ettieb.wType = 'DAY_END_SETTLE'
		--AND ettieb.wYearMth = @sYearMth
		AND (cttc.wSessionID IS NULL OR ettieb.wYearMth = @sYearMth)
		--AND cttc.wSessionID IS NULL
	GROUP BY
		ettieb.wSessionID, 
		cttc.wSessionID,
		etr.wRatio, 
		ettieb.wDate, 
		ettieb.wYearMth

	;WITH cteDaySum AS (
		SELECT 
			stil.wDate,
			CASE WHEN stil.wRatio > 50 THEN 100 ELSE stil.wRatio END AS wRatio,
			SUM(stil.wWinLoss / 10000) AS wTotWinLoss_Date,
			SUM(stil.wRolling / 10000) AS wTotRolling_Date,
			SUM((CASE WHEN (stil.wWithdrawal_Capital + stil.wWithdrawal_Win) > 0 THEN (stil.wCapital - (stil.wWithdrawal_Capital + stil.wWithdrawal_Win)) ELSE stil.wCapital - stil.wTableCheckOutAmt END) * (1 - stil.wRatio / 100) / 10000) AS wTotFundInOutAmt_Date,
			SUM(stil.wHasBet) AS wBetCnt,
			SUM(stil.wHasFundIn) AS wFundInCnt,
			SUM(stil.wTableCheckOutAmt / 10000) AS wTableCheckOutAmt
		FROM #sTelebetInfoList stil
		WHERE 
			stil.wDate = @pDate
		GROUP BY
			stil.wDate, 
			CASE WHEN stil.wRatio > 50 THEN 100 ELSE stil.wRatio END
	), cteMthSum AS (
		SELECT 
			stil.wYearMth,
			CASE WHEN stil.wRatio > 50 THEN 100 ELSE stil.wRatio END AS wRatio,
			SUM(stil.wWinLoss / 10000) AS wTotWinLoss_Month,
			SUM(stil.wRolling / 10000) AS wTotRolling_Month,
			SUM((CASE WHEN (stil.wWithdrawal_Capital + stil.wWithdrawal_Win) > 0 THEN (stil.wCapital - (stil.wWithdrawal_Capital + stil.wWithdrawal_Win)) ELSE stil.wCapital - stil.wTableCheckOutAmt END) * (1 - stil.wRatio / 100) / 10000) AS wTotFundInOutAmt_Month,
			SUM(stil.wTableCheckOutAmt / 10000) AS wTableCheckOutAmt
		FROM #sTelebetInfoList stil
		WHERE 
			stil.wDate <= @pDate
			AND stil.wYearMth = @sYearMth
		GROUP BY
			stil.wYearMth,
			CASE WHEN stil.wRatio > 50 THEN 100 ELSE stil.wRatio END
	), cteCurrPoint AS (
		SELECT 			
			CASE WHEN stil.wRatio > 50 THEN 100 ELSE stil.wRatio END AS wRatio,
			(SUM(stil.wCapital) + SUM(stil.wWinLoss) - SUM(CASE WHEN (stil.wWithdrawal_Capital + stil.wWithdrawal_Win) > 0 THEN (stil.wWithdrawal_Capital + stil.wWithdrawal_Win) ELSE stil.wTableCheckOutAmt END)) / 10000 AS wTotTableCheckOutAmt
		FROM #sTelebetInfoList stil
		WHERE 
			stil.wIsCurrPoint = 'Y'
		GROUP BY
			CASE WHEN stil.wRatio > 50 THEN 100 ELSE stil.wRatio END
	)
	INSERT INTO #rtnLst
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
	    wTotTableCheckOutAmt,
	    wSeq
	)	
	SELECT 
		CASE WHEN ds.wRatio = 0 THEN 'ZeroRatio' ELSE 
			CASE WHEN ds.wRatio = 50 THEN 
				'HalfRatio' 
			ELSE 
				'FullRatio'
			END 
		END AS wType,
		ROUND(ds.wTotWinLoss_Date, 0, 1) * -1 AS wTotWinLoss_Date,
		ROUND(ms.wTotWinLoss_Month, 0, 1) * -1 AS wTotWinLoss_Month,
		ROUND(ds.wTotRolling_Date, 0, 1) AS wTotRolling_Date,
		ROUND(ms.wTotRolling_Month, 0, 1) AS wTotRolling_Month,	
		ds.wBetCnt,
		ds.wFundInCnt,
		ROUND(ds.wTotFundInOutAmt_Date, 0, 1) AS wTotFundInOutAmt_Date,
		ROUND(ms.wTotFundInOutAmt_Month, 0, 1) AS wTotFundInOutAmt_Month,
		ROUND(cp.wTotTableCheckOutAmt, 0, 1) AS wTotTableCheckOutAmt,
		ds.wRatio
	FROM cteDaySum ds
	INNER JOIN cteMthSum ms 
		ON ms.wRatio = ds.wRatio
	INNER JOIN cteCurrPoint cp
		ON cp.wRatio = ds.wRatio
	
	INSERT INTO #rtnLst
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
	    wTotTableCheckOutAmt,
	    wSeq
	)	
	SELECT 
		'ALL' AS wType,
		ROUND(SUM(ds.wTotWinLoss_Date), 0, 1) AS wTotWinLoss_Date,
		ROUND(SUM(ds.wTotWinLoss_Month), 0, 1) AS wTotWinLoss_Month,
		ROUND(SUM(ds.wTotRolling_Date), 0, 1) AS wTotRolling_Date,
		ROUND(SUM(ds.wTotRolling_Month), 0, 1) AS wTotRolling_Month,
		SUM(ds.wBetCnt) AS wBetCnt,
		SUM(ds.wFundInCnt) AS wFundInCnt,
		ROUND(SUM(ds.wTotFundInOutAmt_Date), 0, 1) AS wTotFundInOutAmt_Date,
		ROUND(SUM(ds.wTotFundInOutAmt_Month), 0, 1) AS wTotFundInOutAmt_Month,
		ROUND(SUM(ds.wTotTableCheckOutAmt), 0, 1) AS wTotTableCheckOutAmt,
		999
	FROM #rtnLst ds



	;WITH cteBetInfo AS (
		SELECT 
			eebgh.wSessionID, 
			eebgh.wCompNo,
			eebgh.wCageCodeIn,
			eebgh.wTranDateTime, 
			eebgh.wBetAmt, 
			eebgh.wWinlossAmt 
		FROM telb.eEasyBetGameHist eebgh
		INNER JOIN #sGameHistShift sghs
			ON sghs.wCompNo = eebgh.wCompNo
			AND sghs.wCageCodeIn = eebgh.wCageCodeIn
			AND sghs.wType = 'M'
		WHERE 
			eebgh.wTranType = 'BH'
			AND eebgh.wHasSeat = 'N'
			AND eebgh.wTranDateTime BETWEEN sghs.wStartDateTime AND sghs.wEndDateTime
	),
	cteDaySum AS (
		SELECT 
			'HasSeat' AS wType,
            ROUND(SUM(bi.wWinlossAmt) / 10000, 0, 1) * -1 AS wTotWinLoss_Date,
			ROUND(SUM(bi.wBetAmt) / 10000, 0, 1) AS wTotRolling_Date,
			COUNT(1) AS wBetCnt,
			COUNT(bi.wSessionID) AS wFundInCnt
		FROM cteBetInfo bi
		INNER JOIN #sGameHistShift sghs
			ON sghs.wCompNo = bi.wCompNo
			AND sghs.wCageCodeIn = bi.wCageCodeIn
			AND sghs.wType = 'D'
		WHERE
			bi.wTranDateTime BETWEEN sghs.wStartDateTime AND sghs.wEndDateTime
	),
	cteMthSum AS (
		SELECT 
			'HasSeat' AS wType,
            ROUND(SUM(bi.wWinlossAmt) / 10000, 0, 1) * -1 AS wTotWinLoss_Month,
			ROUND(SUM(bi.wBetAmt) / 10000, 0, 1) AS wTotRolling_Month
		FROM cteBetInfo bi
	),
	cteTmpCount AS (
		SELECT 
			'HasSeat' AS wType,            
			ett.wCustomerRid, 
			ett.wRatio
		FROM cteBetInfo bi
		INNER JOIN #sGameHistShift sghs
			ON sghs.wCompNo = bi.wCompNo
			AND sghs.wCageCodeIn = bi.wCageCodeIn
			AND sghs.wType = 'D'
		INNER JOIN dbo.eTelebetTran ett
			ON ett.wSessionID = bi.wSessionID
		WHERE
			bi.wTranDateTime BETWEEN sghs.wStartDateTime AND sghs.wEndDateTime
		GROUP BY 
			ett.wCustomerRid,
            ett.wRatio
			
	),
	cteCount AS (
	SELECT 
			'HasSeat' AS wType,            
			COUNT(1) AS wFundInCnt
		FROM cteTmpCount bi		
	)
	INSERT INTO #rtnLst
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
	    wTotTableCheckOutAmt,
	    wSeq
	)	
	SELECT cd.wType,
           cd.wTotWinLoss_Date,           
           cm.wTotWinLoss_Month,
		   cd.wTotRolling_Date,
           cm.wTotRolling_Month,
		   cd.wBetCnt,
		   cc.wFundInCnt,
		   0,
		   0,
		   0,
		   101
	FROM cteDaySum cd
	INNER JOIN cteMthSum cm
		ON cm.wType = cd.wType
	INNER JOIN cteCount cc
		ON cc.wType = cd.wType


	
	SELECT wType,
           wTotWinLoss_Date,
           wTotWinLoss_Month,
           wTotRolling_Date,
           wTotRolling_Month,
           wBetCnt,
           wFundInCnt,
           wTotFundInOutAmt_Date,
           wTotFundInOutAmt_Month,
           wTotTableCheckOutAmt
	FROM #rtnLst 
	ORDER BY wSeq

	IF OBJECT_ID('tempdb..#sTelebetInfoList') IS NOT NULL
		DROP TABLE #sTelebetInfoList

	IF OBJECT_ID('tempdb..#sPlaceShift') IS NOT NULL
		DROP TABLE #sPlaceShift

	IF OBJECT_ID('tempdb..#sGameHistShift') IS NOT NULL
		DROP TABLE #sGameHistShift

	IF OBJECT_ID('tempdb..#rtnLst') IS NOT NULL
		DROP TABLE #rtnLst
END
GO

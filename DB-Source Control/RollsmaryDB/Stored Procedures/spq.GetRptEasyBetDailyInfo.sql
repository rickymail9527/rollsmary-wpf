SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

----------------------------------------------------------------------------------------
CREATE PROCEDURE [spq].[GetRptEasyBetDailyInfo]
(
	/*
	EXEC [spq].[GetRptEasyBetDailyInfo] '2017-11-14', 'N','N'
	*/
	@pDate			AS		DATETIME2,
	@pIncludeMonth	AS		CHAR(1),
	@pIncludeAll	AS		CHAR(1)
)
AS
BEGIN

	--/* FOR edmx */
	/*
	Declare @rtnList table
    (
		wSessionID				bigint,
		wTelbCustomerID			varchar(30),
		wCurrCode				varchar(3),
		wAllBetCnt				INT,
		wCapitalSum				numeric(22, 4) default 0,
		wRollingSum				numeric(22, 4) default 0,
		wWinLossSum				numeric(22, 4) default 0,
		wWithdrawal_CapitalSum	numeric(22, 4) default 0,
		wWithdrawal_WinSum		numeric(22, 4) default 0,
		wTableCheckOutAmt		numeric(22, 4) default 0,
		wBPlayRatio				numeric(18, 4) default 0,
		wBplayRatioHold			numeric(18, 4) default 0,
		wIsExit					varchar(1)
	);
	Select * from @rtnList

	return
	--*/
	SET NOCOUNT ON

	Create table #rtnList
	(
		wSessionID				bigint,
		wTelbCustomerID			varchar(30),
		wCurrCode				varchar(3),
		wAllBetCnt				INT,
		wCapitalSum				numeric(22, 4) default 0,
		wRollingSum				numeric(22, 4) default 0,
		wWinLossSum				numeric(22, 4) default 0,
		wWithdrawal_CapitalSum	numeric(22, 4) default 0,
		wWithdrawal_WinSum		numeric(22, 4) default 0,
		wTableCheckOutAmt		numeric(22, 4) default 0,
		wBPlayRatio				numeric(18, 4) default 0,
		wBplayRatioHold			numeric(18, 4) default 0,
		wIsExit					varchar(1)
	);

	CREATE TABLE #sTelebetSessionBPlay
	(
		wSessionID BIGINT,
		wBPlayRatio NUMERIC(18,4)
	)

	CREATE TABLE #sTelebetSessionBetCnt
	(
		wSessionID BIGINT,
		wBetCnt INT
	)

	CREATE TABLE #sPeriodByComp
	(
		wCageCodeIn	VARCHAR(14),
		wStartDate	DATE,
		wEndDate	DATE
	)

	CREATE TABLE #sPlaceShift
	(
		wCageCodeIn	VARCHAR(14),
		wStartDateTime	DATETIME2,
		wEndDateTime	DATETIME2
	)

	--------------------------------------------------------------------------------------------------------
	--取出各公司在pDate裡的Period:
	INSERT INTO #sPeriodByComp
	(
		wCageCodeIn,
		wStartDate,
		wEndDate
	)
	SELECT
		wCageCodeIn,
		CASE WHEN @pIncludeAll = 'Y' THEN NULL 
			ELSE (CASE WHEN @pIncludeMonth = 'Y' THEN msp.wStartDate
			ELSE @pDate END) END AS wStartDate,
		@pDate
	FROM dbo.mSettlePeriod msp
	WHERE msp.wStartDate <= @pDate
	AND msp.wEndDate >= @pDate

	INSERT INTO #sPlaceShift
	(
		wCageCodeIn,
		wStartDateTime,
		wEndDateTime
	)
	SELECT
		pbc.wCageCodeIn,
		sps.wEndDateTime,
		eps.wEndDateTime
	FROM #sPeriodByComp pbc
	LEFT JOIN ePlaceShift sps ON sps.wDate = pbc.wStartDate AND sps.wCageCodeIn = pbc.wCageCodeIn
	LEFT JOIN ePlaceShift eps ON eps.wDate = DATEADD(DAY,1,pbc.wEndDate) AND eps.wCageCodeIn = pbc.wCageCodeIn

	--------------------------------------------------------------------------------------------------------
	--取出相關的好易投紀錄及其B數率以確定該紀錄為A/B數:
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
		SELECT RowID, wAgentCodeIn, wSessionID, wRatio  FROM arch.vwTelebetTran AS vtt WITH (nolock)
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
		FROM arch.vwTelebetTranInfo_EasyBet AS vttieb WITH (nolock)
	), cteTelebetTranDtlBPlay AS (
		SELECT wTelebetTranRid, MAX(wBPlayRefNo) AS wBPlayRefNo
		FROM cteAllTelebetTranDtl ettd
		WHERE ettd.wType = 'FUND_IN' 
		Group by wTelebetTranRid
	)
	INSERT INTO #sTelebetSessionBPlay (wSessionID,wBPlayRatio)
	SELECT ettieb.wSessionID, ISNULL(bpta.wRatio, ett.wRatio) AS wBplayRaito
	FROM cteAllTelebetTranInfo_EasyBet ettieb
		INNER JOIN cteAllTelebetTran ett ON ett.wSessionID = ettieb.wSessionID
		INNER JOIN cteTelebetTranDtlBPlay ettd ON ettd.wTelebetTranRid = ett.RowID
		INNER JOIN #sPeriodByComp pbc ON pbc.wCageCodeIn = ettieb.wCageCodeIn
		LEFT JOIN cteAllBPlayTran bpt ON bpt.wRefNo = ettd.wBPlayRefNo
		LEFT JOIN cteBPlayRatio bpta ON bpta.wBPlayTranRID = bpt.RowID
	WHERE ((ISNULL(pbc.wStartDate, '') = '' OR ettieb.wDate >= pbc.wStartDate)
		AND (ISNULL(pbc.wEndDate, '') = '' OR ettieb.wDate <= pbc.wEndDate))		
		AND ettieb.wType = 'DAY_END_SETTLE'
	Group by ettieb.wSessionID, ISNULL(bpta.wRatio, ett.wRatio)

	--------------------------------------------------------------------------------------------------------
	--取出投注次數
	INSERT INTO #sTelebetSessionBetCnt (
		wSessionID,
		wBetCnt
	)
	SELECT ebgh.wSessionID, COUNT(ebgh.RowID)
	FROM telb.eEasyBetGameHist ebgh
	INNER JOIN #sPlaceShift ps ON ps.wCageCodeIn = ebgh.wCageCodeIn
	WHERE ((ISNULL(ps.wStartDateTime, '') = '' OR ebgh.wTranDateTime >= ps.wStartDateTime)
		AND (ISNULL(ps.wEndDateTime, '') = '' OR ebgh.wTranDateTime <= ps.wEndDateTime))
		AND ebgh.wTranType = 'BH'
	Group by ebgh.wSessionID

	;With cteAllTelebetTranInfo_EasyBet AS
	(
		SELECT ettib.RowID, ettib.wSessionID, ettib.wHasBet, ettib.wCapital, ettib.wRolling, ettib.wWinLoss, ettib.wWithdrawal_Capital,
			ettib.wWithdrawal_Win, ettib.wTableCheckOutAmt, ettib.wCageCodeIn, ettib.wDate, ettib.wType
		FROM dbo.eTelebetTranInfo_EasyBet AS ettib WITH (NOLOCK)
		UNION
		SELECT vttib.RowID, vttib.wSessionID, vttib.wHasBet, vttib.wCapital, vttib.wRolling, vttib.wWinLoss, vttib.wWithdrawal_Capital,
			vttib.wWithdrawal_Win, vttib.wTableCheckOutAmt, vttib.wCageCodeIn, vttib.wDate, vttib.wType
		FROM arch.vwTelebetTranInfo_EasyBet AS vttib WITH (NOLOCK)
	),
	cteAllTelebetTranDtl AS (
		SELECT ettd.RowID, ettd.wTelebetTranRid, ettd.wType, ettd.wCurDateTime
		FROM dbo.eTelebetTranDtl AS ettd WITH (nolock)
		UNION ALL
		SELECT vttd.RowID, vttd.wTelebetTranRid, vttd.wType, vttd.wCurDateTime
		FROM arch.vwTelebetTranDtl AS vttd WITH (nolock)
	),
	cteAllTelebetTran AS (
		SELECT ett.RowID, ett.wSessionID, ett.wCageCodeIn, ett.wCustomerRid, ett.wCurrCode
		FROM dbo.eTelebetTran AS ett WITH (nolock)
		UNION ALL
		SELECT vtt.RowID, vtt.wSessionID, vtt.wCageCodeIn, vtt.wCustomerRid, vtt.wCurrCode
		FROM arch.vwTelebetTran AS vtt WITH (nolock)
	),
	cteSessionSum AS
	(
		SELECT ettieb.wSessionID,
			SUM(ettieb.wCapital) AS wCapitalSum,
			SUM(ettieb.wRolling) AS wRollingSum,
			SUM(ettieb.wWinLoss) AS wWinLossSum,
			SUM(ettieb.wWithdrawal_Capital) AS wWithdrawal_CapitalSum,
			SUM(ettieb.wWithdrawal_Win) AS wWithdrawal_WinSum,
			SUM(ettieb.wTableCheckOutAmt) AS wTableCheckOutAmt
		FROM cteAllTelebetTranInfo_EasyBet ettieb
		INNER JOIN #sPeriodByComp pbc 
			ON pbc.wCageCodeIn = ettieb.wCageCodeIn
		WHERE ((ISNULL(pbc.wStartDate, '') = '' OR ettieb.wDate >= pbc.wStartDate)
			AND (ISNULL(pbc.wEndDate, '') = '' OR ettieb.wDate <= pbc.wEndDate))
			AND ettieb.wType = 'DAY_END_SETTLE'
		GROUP BY ettieb.wSessionID
	),
	cteCheckOutList AS (
		SELECT 
			eebgi.wSessionID 
		FROM telb.eEasyBetGameInfo eebgi
		INNER JOIN #sPlaceShift sps
			ON sps.wCageCodeIn = eebgi.wCageCodeIn
		WHERE 
			eebgi.wCheckOutDateTime <= sps.wEndDateTime
	)
	INSERT INTO #rtnList
	SELECT tt.wSessionID,
		c.wTelbCustomerID,
		tt.wCurrCode,
		ISNULL(tsbc.wBetCnt,0) AS wAllBetCnt,
		ss.wCapitalSum,
		ss.wRollingSum,
		ss.wWinLossSum,
		ss.wWithdrawal_CapitalSum,
		ss.wWithdrawal_WinSum,
		ss.wTableCheckOutAmt,
		tsb.wBPlayRatio,
		tsb.wBPlayRatio AS wBplayRatioHold,
		CASE WHEN ISNULL(eebgi.wSessionID,0) > 0 THEN 'Y' ELSE 'N' END AS wIsExit
	FROM cteAllTelebetTran tt
	INNER JOIN cteSessionSum ss ON ss.wSessionID = tt.wSessionID
	INNER JOIN #sTelebetSessionBPlay tsb ON tsb.wSessionID = tt.wSessionID
	INNER JOIN #sPeriodByComp pbc ON pbc.wCageCodeIn = tt.wCageCodeIn
	LEFT JOIN #sTelebetSessionBetCnt tsbc ON tsbc.wSessionID = tt.wSessionID
	INNER JOIN dbo.mCustomer c ON c.RowID = tt.wCustomerRid AND c.wIsTelbet = 'Y'	
	LEFT JOIN cteCheckOutList eebgi
		ON eebgi.wSessionID = tt.wSessionID
		


	--------------------------------------------------------------------------------------------------------  
	Select  *  From #rtnList
	Order by wTelbCustomerID, wSessionID


	IF OBJECT_ID('tempdb..#rtnList') IS NOT NULL
		DROP TABLE #rtnList
	IF OBJECT_ID('tempdb..#sTelebetSessionBPlay') IS NOT NULL
		DROP TABLE #sTelebetSessionBPlay
	IF OBJECT_ID('tempdb..#sPeriodByComp') IS NOT NULL
		DROP TABLE #sPeriodByComp
	IF OBJECT_ID('tempdb..#sPlaceShift') IS NOT NULL
		DROP TABLE #sPlaceShift
	IF OBJECT_ID('tempdb..#sTelebetSessionBetCnt') IS NOT NULL
		DROP TABLE #sTelebetSessionBetCnt
END
GO

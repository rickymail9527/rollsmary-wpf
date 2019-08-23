SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetMDCashAgentInfo] (
	/*
		版面: 其他-->市場部代理管理Lst
		
		exec [spq].[GetMDCashAgentInfo] 24,'2400000001','201510', 10, 10000000010003,1000002506, 'Y', '', ''
	*/
	@pMainCompNo	INT,
	@pMainCageCodeIn  VARCHAR(14),
	@pYearMth		VARCHAR(6),
	@pDeptRid		BIGINT,
	@pTeamRid		BIGINT,
	@pUsrRid		BIGINT,
	@pIsCurMth		CHAR(1),
	@pLineGrp       NVARCHAR(10),--2017-05-17 R#30577 加上wLineGrp處理
	@pSort			VARCHAR(200),
	@pPageSize		INT = 20,
	@pPageNum		INT = 1
	)
AS
BEGIN
	SET NOCOUNT ON;

	--DECLARE @sUseArch VARCHAR(1)
	------------------------------------------------------------
	--For dbml
	/*--
	DECLARE @sTemp TABLE(
		wAgentCodeIn VARCHAR(14),
        wAgentCode_Display NVARCHAR(30),
        wAgentCName NVARCHAR(50),
		wAgentGamblersRatio NVARCHAR(30),
        wLastInDateTime DATETIME2(7),
		wTotRollingCnt int,
        wPhoneContactCount int,
        wMeetingCount int,
        wLastContactDateTime DATETIME2(7),
        wCurYearRolling DECIMAL(18, 4),
        wPrevYearRolling DECIMAL(18, 4),
        wBeforeLastYearRolling DECIMAL(18, 4),
        wCurYearWinLoss DECIMAL(18, 4),
        wPrevYearWinLoss DECIMAL(18, 4),
        wBeforeLastYearWinLoss DECIMAL(18, 4),
        wPrevRollingKey DECIMAL(18, 4),
        wCurRollingKey DECIMAL(18, 4),
        wPrevTotRolling DECIMAL(18, 4),
        wCurTotRolling DECIMAL(18, 4),
        wPrevMthRollingCnt int,
        wCurMthRollingCnt int,
        wPrevMthCustWinLoss DECIMAL(18, 4),
        wCurMthCustWinLoss DECIMAL(18, 4),
		wTotRolling DECIMAL(18,4),
		wTotWinLoss DECIMAL(18,4),
		wYearMth INT,
		wRecordCount int,
		wNotContactCount int
	)
	SELECT * FROM @sTemp
	RETURN;
	*/
	------------------------------------------------------------
	CREATE TABLE #sRespAgentList (
		wAgentCodeIn VARCHAR(14)
	)
    
	------------------------------------------------------------
    -- 代理/玩家比例
	CREATE TABLE #sAccountType (
		wAgentCodeIn VARCHAR(14), 
		wAgentCount INT,
		wGamblersCount INT,
		wAgentCapital DECIMAL(18,4),
		wGameblersCaptial DECIMAL(18,4),
		wAgentype VARCHAR(20)
	);
		 
	INSERT INTO #sAccountType
	        ( wAgentCodeIn ,
	          wAgentCount ,
	          wGamblersCount ,
	          wAgentCapital ,
	          wGameblersCaptial ,
	          wAgentype
	        )
	EXEC [spq].[GetAgentTypeRatioV2] '','','',0

	--Get Currency Rate-----------------------------------------
	CREATE TABLE #tmpCurrRate (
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

	INSERT INTO #tmpCurrRate (
		wCurrCode,
		wCName,
		wEName,
		wFxRate,
		wFxRateDivide,
		wFxRate_Mth,
		wFxRateDivide_Mth,
		wToCurrCode,
		wCurrCodeAvailable
		)
	SELECT wCurrCode,
		wCName,
		wEName,
		wFxRate,
		wFxRateDivide,
		wFxRate_Mth,
		wFxRateDivide_Mth,
		wToCurrCode,
		wCurrCodeAvailable
	FROM [dbo].[fnGetCurrList_All]('', 'HKD', '', '')

	------------------------------------------------------------
	DECLARE @sRespAgentCount	INT
	DECLARE @sCurYear			VARCHAR(4)
	DECLARE @sPrevYear			VARCHAR(4)
	DECLARE @sBeforeLastYear	VARCHAR(4)
	DECLARE @sPrevYearMth		VARCHAR(6)
	DECLARE @sLastDate			DATE

	SET @sCurYear = ( CONVERT(NVARCHAR(4), convert(DATETIME, @pYearMth + '01'), 112) )
	SET @sPrevYear = ( CONVERT(NVARCHAR(4), DATEADD(YEAR, -1, convert(DATETIME, @pYearMth + '01')), 112) )
	SET @sBeforeLastYear = ( CONVERT(NVARCHAR(4), DATEADD(YEAR, -2, convert(DATETIME, @pYearMth + '01')), 112) )
	SET @sPrevYearMth = ( CONVERT(NVARCHAR(6), DATEADD(MONTH, -1, convert(DATETIME, @pYearMth + '01')), 112) )

	--default sorting
	IF ISNULL(@pSort, '') = ''
	BEGIN
		SET @pSort = (
				SELECT TOP 1 wDefaultSort
				FROM mFunctionSort
				WHERE wFunctionCd = 'MDDASHBOARD'
					AND wDataType = 'GetMDCashAgentInfo'
				)
	END

	IF (@pIsCurMth = 'N')
	BEGIN
		SELECT @sLastDate = msp.wEndDate
		FROM dbo.mSettlePeriod msp
		WHERE msp.wCompNo = @pMainCompNo
			And msp.wCageCodeIn = @pMainCageCodeIn
			AND msp.wYear + msp.wMonth = @pYearMth

		SELECT @sLastDate = mac.wDate
		FROM dbo.mAgentCredit mac
		WHERE mac.wDate <= @sLastDate
			AND mac.wType = 'DATE'

	END

	-------------------------------------------------------------
	--Get user Agent follow list
	INSERT INTO #sRespAgentList
	        ( wAgentCodeIn )
	SELECT DISTINCT maf.wAgentCodeIn
	FROM dbo.mAgentFollow maf
	INNER JOIN dbo.mAgentFollowDtl mafd
		ON mafd.wAgentFollowRid = maf.RowID
	LEFT JOIN dbo.mAgentCredit mac
		ON mac.wAgentCodeIn = maf.wAgentCodeIn
	LEFT JOIN dbo.mAgent ma 
		ON ma.wAgentCodeIn = maf.wAgentCodeIn
	WHERE maf.wStatus = 'A'
		AND maf.wYearMth = ''
		AND maf.wDeptRid = @pDeptRid
		AND maf.wTeamRid = @pTeamRid
		AND mafd.wUsrRid = @pUsrRid
		AND ((mafd.wYearMth = '' AND @pIsCurMth = 'Y') OR (mafd.wYearMth = @pYearMth AND @pIsCurMth = 'N'))
		AND ((mac.wType = 'LIVE' AND @pIsCurMth = 'Y') OR (mac.wDate = @sLastDate AND @pIsCurMth = 'N') OR mac.wType IS NULL)
		AND (ISNULL(wCapitalAmt, 0) + ISNULL(wMthInterestAmt, 0) + ISNULL(wCreditAmt, 0) + ISNULL(wCreditCapitalAmt, 0) + ISNULL(wMasterCasinoCreditAmt, 0)) = 0
		AND (@pLineGrp = '' OR @pLineGrp IN (ma.wLineGrp,ma.wViewGrp)) --2017-05-17 R#30577 加上wLineGrp處理
	-------------------------------------------------------------
	--SELECT @sUseArch = dbo.fnGetUseArch(@pYearMth + '01')
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheRollTran VARCHAR(1);

	SET @sTable = 'eRollTran';
	SET @sDateTime = @pYearMth + '01';
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheRollTran OUTPUT;
   ;With cteAllRollTran AS
	(
		Select RowID, wAgentCodeIn, wPeriodCodeIn, wInDateTime, wCustWinLoss, wCurrCode from arch.vwRollTran WITH (nolock) WHERE @sUseArcheRollTran = 'Y'
		UNION ALL
		Select RowID, wAgentCodeIn, wPeriodCodeIn, wInDateTime, wCustWinLoss, wCurrCode from dbo.eRollTran WITH (nolock)
	), cteAllRollTranDtl AS
	(
		Select RowID, wAgentCodeIn, wRolling, wFxRate, wFxRateChip, wYear, wMonth, wSetType from arch.vwRollTranDtl WITH (nolock) WHERE @sUseArcheRollTran = 'Y'
		UNION ALL
		Select RowID, wAgentCodeIn, wRolling, wFxRate, wFxRateChip, wYear, wMonth, wSetType from dbo.eRollTranDtl WITH (nolock)
	),
	cteLastRolling
	AS (
		--Get Agent last rolling in datetime 
		SELECT sral.wAgentCodeIn,
			MAX(ert.wInDateTime) AS wLastInDateTime,
			COUNT(0) AS wTotRollingCnt
		FROM #sRespAgentList sral
		LEFT JOIN cteAllRollTran ert
			ON ert.wAgentCodeIn = sral.wAgentCodeIn
		LEFT JOIN dbo.mSettlePeriod msp
			ON msp.wPeriodCodeIn = ert.wPeriodCodeIn
		WHERE msp.wYear + msp.wMonth = @pYearMth
		GROUP BY sral.wAgentCodeIn
		),
     cteAllAgentContact AS (
	   SELECT 
		  mac.wContactMethod,
		  mac.wContactDateTime,
		  mac.wAgentCodeIn,
		  mac.wStatus,
		  mac.wDeptRid,
		  mac.wTeamRid,
		  mac.wContactPersonRid
	   FROM dbo.eAgentContact AS mac

	   UNION ALL 
	   
	   SELECT  
		  vac.wContactMethod,
		  vac.wContactDateTime,
		  vac.wAgentCodeIn,
		  vac.wStatus,
		  vac.wDeptRid,
		  vac.wTeamRid,
		  vac.wContactPersonRid
	   FROM arch.vwAgentContact AS vac
	),
	cteLastContactAgentInfo
	AS (
		--Get Agent last contact datetime and count
		SELECT sral.wAgentCodeIn,
			SUM(CASE WHEN (eac.wContactMethod = 'PHONE') THEN 1 ELSE 0 END) AS wPhoneContactCount,
			SUM(CASE WHEN (eac.wContactMethod = 'MEETING') THEN 1 ELSE 0 END) AS wMeetingCount,
			MAX(eac.wContactDateTime) AS wLastContactDateTime
		FROM #sRespAgentList sral
		LEFT JOIN cteAllAgentContact eac
			ON sral.wAgentCodeIn = eac.wAgentCodeIn
		WHERE eac.wStatus = 'A'
			AND eac.wDeptRid = @pDeptRid
			AND eac.wTeamRid = @pTeamRid
			AND eac.wContactPersonRid = @pUsrRid
		GROUP BY sral.wAgentCodeIn
		),
	cteYearRollingList AS (
		--Get 3 Year Rolling amount
		SELECT sral.wAgentCodeIn,
			SUM(CASE WHEN (msp.wYear = @sCurYear) THEN ISNULL(mabrm.wRollingAPlayHKD, 0) + ISNULL(mabrm.wRollingBPlayHKD, 0) + (ISNULL(mabrm.wRollingInstantSettledAPlayHKD, 0) * -1) + (ISNULL(mabrm.wRollingInstantSettledBPlayHKD, 0) * -1) ELSE 0 END) AS wCurYearRolling,
			SUM(CASE WHEN (msp.wYear = @sPrevYear) THEN ISNULL(mabrm.wRollingAPlayHKD, 0) + ISNULL(mabrm.wRollingBPlayHKD, 0) + (ISNULL(mabrm.wRollingInstantSettledAPlayHKD, 0) * -1) + (ISNULL(mabrm.wRollingInstantSettledBPlayHKD, 0) * -1) ELSE 0 END) AS wPrevYearRolling,
			SUM(CASE WHEN (msp.wYear = @sBeforeLastYear) THEN ISNULL(mabrm.wRollingAPlayHKD, 0) + ISNULL(mabrm.wRollingBPlayHKD, 0) + (ISNULL(mabrm.wRollingInstantSettledAPlayHKD, 0) * -1) + (ISNULL(mabrm.wRollingInstantSettledBPlayHKD, 0) * -1) ELSE 0 END) AS wBeforeLastYearRolling
		FROM #sRespAgentList sral
		LEFT JOIN dbo.mAgentBalRollingMonth mabrm
			ON mabrm.wAgentCodeIn = sral.wAgentCodeIn
		LEFT JOIN dbo.mSettlePeriod msp
			ON mabrm.wYearMth = (msp.wYear + msp.wMonth)
				AND mabrm.wCompNo = msp.wCompNo
				AND mabrm.wCageCodeIn = msp.wCageCodeIn
		WHERE msp.wYear BETWEEN @sCurYear AND @sBeforeLastYear
		GROUP BY sral.wAgentCodeIn
	),
	cteYearWinlossList AS (
		--Get 3 Year Winloss Amount
		SELECT sral.wAgentCodeIn,
			SUM(CASE WHEN (msp.wYear = @sCurYear) THEN ISNULL(ert.wCustWinLoss, 0) * ISNULL(tcr.wFxRate_Mth, 1) ELSE 0 END) AS wCurYearWinLoss,
			SUM(CASE WHEN (msp.wYear = @sPrevYear) THEN ISNULL(ert.wCustWinLoss, 0) * ISNULL(tcr.wFxRate_Mth, 1) ELSE 0 END) AS wPrevYearWinLoss,
			SUM(CASE WHEN (msp.wYear = @sBeforeLastYear) THEN ISNULL(ert.wCustWinLoss, 0) * ISNULL(tcr.wFxRate_Mth, 1) ELSE 0 END) AS wBeforeLastYearWinLoss
		FROM #sRespAgentList sral
		LEFT JOIN cteAllRollTran ert
			ON ert.wAgentCodeIn = sral.wAgentCodeIn
		LEFT JOIN dbo.mSettlePeriod msp
			ON msp.wPeriodCodeIn = ert.wPeriodCodeIn
		LEFT JOIN #tmpCurrRate tcr
			ON tcr.wCurrCode = ert.wCurrCode
		WHERE msp.wYear BETWEEN @sCurYear AND @sBeforeLastYear
		GROUP BY sral.wAgentCodeIn
	),
	cteMonthRolling AS (
		--Get month Rolling, RollingKey
		SELECT sral.wAgentCodeIn,
			SUM(CASE WHEN ((ertd.wYear + ertd.wMonth) = @sPrevYear AND wSetType = 'KEY') THEN ISNULL(ertd.wRolling, 0) * ISNULL(ertd.wFxRate, 0) * ISNULL(ertd.wFxRateChip, 0) ELSE 0 END) AS wPrevRollingKey,
			SUM(CASE WHEN ((ertd.wYear + ertd.wMonth) = @pYearMth AND wSetType = 'KEY') THEN ISNULL(ertd.wRolling, 0) * ISNULL(ertd.wFxRate, 0) * ISNULL(ertd.wFxRateChip, 0) ELSE 0 END) AS wCurRollingKey,
			SUM(CASE WHEN ((ertd.wYear + ertd.wMonth) = @sPrevYear) THEN ISNULL(ertd.wRolling, 0) * ISNULL(ertd.wFxRate, 0) * ISNULL(ertd.wFxRateChip, 0) ELSE 0 END) AS wPrevTotRolling,
			SUM(CASE WHEN ((ertd.wYear + ertd.wMonth) = @pYearMth) THEN ISNULL(ertd.wRolling, 0) * ISNULL(ertd.wFxRate, 0) * ISNULL(ertd.wFxRateChip, 0) ELSE 0 END) AS wCurTotRolling
		FROM #sRespAgentList sral
		LEFT JOIN cteAllRollTranDtl ertd
			ON ertd.wAgentCodeIn = sral.wAgentCodeIn
		WHERE (ertd.wYear + ertd.wMonth) IN (@pYearMth, @sPrevYear)
		GROUP BY sral.wAgentCodeIn
	),
	cteMonthRollCount AS (
		--Get month RollingCount, Winloss
		SELECT sral.wAgentCodeIn,
			SUM(CASE WHEN ((msp.wYear + msp.wMonth) = @sPrevYear) THEN 1 ELSE 0 END) AS wPrevMthRollingCnt,
			SUM(CASE WHEN ((msp.wYear + msp.wMonth) = @pYearMth) THEN 1 ELSE 0 END) AS wCurMthRollingCnt,
			SUM(CASE WHEN ((msp.wYear + msp.wMonth) = @sPrevYear) THEN ISNULL(ert.wCustWinLoss, 0) * ISNULL(tcr.wFxRate_Mth, 1) ELSE 0 END) AS wPrevMthCustWinLoss,
			SUM(CASE WHEN ((msp.wYear + msp.wMonth) = @pYearMth) THEN ISNULL(ert.wCustWinLoss, 0) * ISNULL(tcr.wFxRate_Mth, 1) ELSE 0 END) AS wCurMthCustWinLoss
		FROM #sRespAgentList sral
		LEFT JOIN cteAllRollTran ert
			ON ert.wAgentCodeIn = sral.wAgentCodeIn
		LEFT JOIN dbo.mSettlePeriod msp
			ON msp.wPeriodCodeIn = ert.wPeriodCodeIn
		LEFT JOIN #tmpCurrRate tcr
			ON tcr.wCurrCode = ert.wCurrCode
		WHERE (msp.wYear + msp.wMonth) IN (@pYearMth, @sPrevYear)
		GROUP BY sral.wAgentCodeIn
	),
	cteTotalRolling AS (
		--Get  Rolling
		SELECT sral.wAgentCodeIn,			
			SUM( ISNULL(ertd.wRolling, 0) * ISNULL(ertd.wFxRate, 0) * ISNULL(ertd.wFxRateChip, 0)) AS wTotRolling
		FROM #sRespAgentList sral
		LEFT JOIN cteAllRollTranDtl ertd
			ON ertd.wAgentCodeIn = sral.wAgentCodeIn
		GROUP BY sral.wAgentCodeIn
	),
	cteTotalWinlossList AS (
		--Get total Winloss Amount
		SELECT sral.wAgentCodeIn,
			SUM(ISNULL(ert.wCustWinLoss, 0) * ISNULL(tcr.wFxRate_Mth, 1)) AS wTotWinLoss,
			COUNT(0) AS wTotRollingCnt
		FROM #sRespAgentList sral
		LEFT JOIN dbo.eRollTran ert
			ON ert.wAgentCodeIn = sral.wAgentCodeIn
		LEFT JOIN dbo.mSettlePeriod msp
			ON msp.wPeriodCodeIn = ert.wPeriodCodeIn
		LEFT JOIN #tmpCurrRate tcr
			ON tcr.wCurrCode = ert.wCurrCode
		GROUP BY sral.wAgentCodeIn
	),
	cteAIOPeriod AS (
		SELECT maiop.wAgentCodeIn,
		 CASE WHEN (SUM(maiop.wOutCount) = 0) 
			  THEN 0 
		   ELSE CAST(CAST(SUM(maiop.wOutDateCount) AS NUMERIC(18, 4)) / CAST(SUM(maiop.wOutCount) AS NUMERIC(18, 4)) AS NUMERIC(18, 0)) END AS wDateCount,
		   maiop.wYear,
		   maiop.wMonth
		FROM dbo.mAgentInOutPeriod maiop
			INNER JOIN #sRespAgentList ral ON maiop.wAgentCodeIn = ral.wAgentCodeIn
		WHERE (maiop.wYear + maiop.wMonth ) = @pYearMth AND maiop.wType = 'A'
		GROUP BY maiop.wAgentCodeIn ,  maiop.wYear,
		   maiop.wMonth	
	),
	cteData AS (
		SELECT sral.wAgentCodeIn,
			ma.wAgentCode_Display,
			ma.wCName AS wAgentCName,
			ISNULL(sat.wAgentype, '') AS wAgentGamblersRatio,
			clr.wLastInDateTime ,
			clr.wTotRollingCnt AS wCurTotRollingCnt ,
			ISNULL(clcai.wPhoneContactCount, 0) AS wPhoneContactCount,
			ISNULL(clcai.wMeetingCount, 0) AS wMeetingCount,
			clcai.wLastContactDateTime  ,
			ISNULL(cyrl.wCurYearRolling, 0) AS wCurYearRolling,
			ISNULL(cyrl.wPrevYearRolling, 0) AS wPrevYearRolling,
			ISNULL(cyrl.wBeforeLastYearRolling, 0) AS wBeforeLastYearRolling,
			ISNULL(cywll.wCurYearWinLoss, 0) AS wCurYearWinLoss,
			ISNULL(cywll.wPrevYearWinLoss, 0) AS wPrevYearWinLoss,
			ISNULL(cywll.wBeforeLastYearWinLoss, 0) AS wBeforeLastYearWinLoss,
			ISNULL(cmr.wPrevRollingKey, 0) AS wPrevRollingKey,
			ISNULL(cmr.wCurRollingKey, 0) AS wCurRollingKey,
			ISNULL(cmr.wPrevTotRolling, 0) AS wPrevTotRolling,
			ISNULL(cmr.wCurTotRolling, 0) AS wCurTotRolling,
			ISNULL(cmrc.wPrevMthRollingCnt, 0) AS wPrevMthRollingCnt,
			ISNULL(cmrc.wCurMthRollingCnt, 0) AS wCurMthRollingCnt ,
			ISNULL(cmrc.wPrevMthCustWinLoss, 0) AS wPrevMthCustWinLoss,
			ISNULL(cmrc.wCurMthCustWinLoss, 0) AS wCurMthCustWinLoss,
			ISNULL(tr.wTotRolling,0) AS wTotRolling,
			ISNULL(ctwl.wTotWinLoss,0) AS wTotWinLoss,
			ctwl.wTotRollingCnt,
			CAST(ISNULL(ap.wDateCount,0) AS INT) AS wYearMth
		FROM #sRespAgentList sral
		INNER JOIN dbo.mAgent ma
			ON ma.wAgentCodeIn = sral.wAgentCodeIn
		LEFT JOIN cteLastRolling clr
			ON clr.wAgentCodeIn = sral.wAgentCodeIn
		LEFT JOIN cteLastContactAgentInfo clcai
			ON clcai.wAgentCodeIn = sral.wAgentCodeIn
		LEFT JOIN cteYearRollingList cyrl
			ON cyrl.wAgentCodeIn = clcai.wAgentCodeIn
		LEFT JOIN cteYearWinlossList cywll
			ON cywll.wAgentCodeIn = sral.wAgentCodeIn
		LEFT JOIN cteTotalWinlossList ctwl
			ON ctwl.wAgentCodeIn = sral.wAgentCodeIn
		LEFT JOIN cteMonthRolling cmr
			ON cmr.wAgentCodeIn = sral.wAgentCodeIn
		LEFT JOIN cteMonthRollCount cmrc
			ON cmrc.wAgentCodeIn = sral.wAgentCodeIn
		LEFT JOIN cteTotalRolling tr
			ON tr.wAgentCodeIn = sral.wAgentCodeIn
		LEFT JOIN #sAccountType sat
			ON sat.wAgentCodeIn = sral.wAgentCodeIn
		LEFT JOIN cteAIOPeriod  ap 
			ON ap.wAgentCodeIn = sral.wAgentCodeIn
	),
	cteCnt AS (
		SELECT COUNT(1) AS wRecordCount
		FROM cteData cd
	),
	cteNotContactCnt AS (
		SELECT COUNT(1) AS wNotContactCount
		FROM cteData cd
		WHERE (
				DATEDIFF(DAY, wLastContactDateTime, GETDATE()) > 30
				OR wLastContactDateTime IS NULL
				)
	)
	SELECT cd.wAgentCodeIn ,
           cd.wAgentCode_Display ,
           cd.wAgentCName ,
           cd.wAgentGamblersRatio ,
           cd.wLastInDateTime ,
		   cd.wCurTotRollingCnt,
		   cd.wTotRollingCnt,
           cd.wPhoneContactCount ,
           cd.wMeetingCount ,
           cd.wLastContactDateTime ,
           cd.wCurYearRolling ,
           cd.wPrevYearRolling ,
           cd.wBeforeLastYearRolling ,
           cd.wCurYearWinLoss ,
           cd.wPrevYearWinLoss ,
           cd.wBeforeLastYearWinLoss ,
           cd.wPrevRollingKey ,
           cd.wCurRollingKey ,
           cd.wPrevTotRolling ,
           cd.wCurTotRolling ,
           cd.wPrevMthRollingCnt ,
           cd.wCurMthRollingCnt ,
           cd.wPrevMthCustWinLoss ,
           cd.wCurMthCustWinLoss,
		   cd.wTotRolling,
		   cd.wTotWinLoss,
		   cd.wYearMth,
		   cc.wRecordCount,
		   cncc.wNotContactCount
	FROM cteData cd,
		cteCnt cc,
		cteNotContactCnt cncc
	ORDER BY 
		CASE WHEN CHARINDEX('|wLastContactDateTime_DESC|', @pSort) = 1 THEN cd.wLastContactDateTime END DESC,
		CASE WHEN CHARINDEX('|wLastContactDateTime|', @pSort) = 1 THEN cd.wLastContactDateTime END,
		
		--20170626 R#32982 (OP#8146)市場部代理管理修改 
		CASE WHEN CHARINDEX('|wLastInDateCountStr_DESC|', @pSort) = 1 THEN cd.wLastInDateTime END ,-- wLastInDateCountStr = (當前時間-wLastInDateTime),所以DESC與ASC相反
		CASE WHEN CHARINDEX('|wLastInDateCountStr|', @pSort) = 1 THEN cd.wLastInDateTime END DESC,

		CASE WHEN CHARINDEX('|wLastContactDateCountStr_DESC|', @pSort) = 1 THEN cd.wLastContactDateTime END ,-- wLastContactDateCountStr = (當前時間-wLastContactDateTime),所以DESC與ASC相反
		CASE WHEN CHARINDEX('|wLastContactDateCountStr|', @pSort) = 1 THEN cd.wLastContactDateTime END DESC,
		
		CASE WHEN CHARINDEX('|wCurTotRolling_DESC|', @pSort) = 1 THEN cd.wCurTotRolling END DESC,
		CASE WHEN CHARINDEX('|wCurTotRolling|', @pSort) = 1 THEN cd.wCurTotRolling END,
							
		CASE WHEN CHARINDEX('|wYearMth_DESC|', @pSort) = 1 THEN cd.wYearMth END DESC,
		CASE WHEN CHARINDEX('|wYearMth|', @pSort) = 1 THEN cd.wYearMth END ,
		cd.wAgentCodeIn 

		--不需要分頁 20170905  Task #37040 市場部代理管理
		--OFFSET @pPageSize * (@pPageNum - 1) ROWS
		--FETCH NEXT @pPageSize ROWS ONLY


	-------------------------------------------------------------
	IF OBJECT_ID('tempdb..#sAccountType') IS NOT NULL
		DROP TABLE #sAccountType
	IF OBJECT_ID('tempdb..#tmpCurrRate') IS NOT NULL
		DROP TABLE #tmpCurrRate
	IF OBJECT_ID('tempdb..#sRespAgentList') IS NOT NULL
		DROP TABLE #sRespAgentList
		
END
	






GO

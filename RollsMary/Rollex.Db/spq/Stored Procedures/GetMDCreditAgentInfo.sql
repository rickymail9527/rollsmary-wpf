CREATE PROCEDURE [spq].[GetMDCreditAgentInfo] (
	/*
		版面: 其他-->市場部代理管理Lst
		
		exec [spq].[GetMDCreditAgentInfo] 24,'2400000001','201510', 10, '10000000010003',1000002506, 'Y', '', ''
	*/
	@pMainCompNo	INT,
	@pMainCageCodeIn    VARCHAR(14),
	@pYearMth		VARCHAR(6),
	@pDeptRid		BIGINT,
	@pTeamRid		BIGINT,
	@pUsrRid		BIGINT,
	@pIsCurMth		CHAR(1),
	@pLineGrp       NVARCHAR(10), --2017-05-17 R#30577 加上wLineGrp處理
	@pSort			VARCHAR(200),
	@pPageSize		INT = 20,
	@pPageNum		INT = 1
	)
AS
BEGIN
	SET NOCOUNT ON;
	------------------------------------------------------------
	--For dbml
	/*	-
	DECLARE @sTemp TABLE(
		wAgentCodeIn VARCHAR(14),
		wAgentCode_Display NVARCHAR(30),
		wAgentCName NVARCHAR(30),
		wAgentGamblersRatio NVARCHAR(30),
		wLastInDateTime DATETIME2(2),
		wPhoneContactCount int,
		wMeetingCount int,
		wLastContactDateTime DATETIME2(2),
		wPrevCashRolling DECIMAL(18, 4),
		wPrevMarkerRolling DECIMAL(18, 4),
		wPrevCNYRolling DECIMAL(18, 4),
		wCurCashRolling DECIMAL(18, 4),
		wCurMarkerRolling DECIMAL(18, 4),
		wCurCNYRolling DECIMAL(18, 4),
		wPrevOperateRolling DECIMAL(18, 4),
		wCurOperateRolling DECIMAL(18, 4),
		wCredit_Sum DECIMAL(18, 4),
		wRealOutstanding_Sum DECIMAL(18, 4),
		wRealOutstanding_OD_Sum DECIMAL(18, 4),
		wYearMth INT,
		wRecordCount int,
		wNotContactCount int
	)
	SELECT * FROM @sTemp
	RETURN;
	-*/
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
	DECLARE @sPrevYearMth		VARCHAR(6)
	DECLARE @sLastDate			DATE

	SET @sPrevYearMth = ( CONVERT(NVARCHAR(6), DATEADD(MONTH, -1, convert(DATETIME, @pYearMth + '01')), 112) )
	
	--default sorting
	IF ISNULL(@pSort, '') = ''
	BEGIN
		SET @pSort = (
				SELECT TOP 1 wDefaultSort
				FROM mFunctionSort
				WHERE wFunctionCd = 'MDDASHBOARD'
					AND wDataType = 'GetMDCreditAgentInfo'
				)
	END

	IF (@pIsCurMth = 'N')
	BEGIN
		SELECT @sLastDate = msp.wEndDate
		FROM dbo.mSettlePeriod msp
		WHERE msp.wCompNo = @pMainCompNo
			AND wCageCodeIn = @pMainCageCodeIn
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
	SELECT maf.wAgentCodeIn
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
		AND ((mac.wType = 'LIVE' AND @pIsCurMth = 'Y') OR (mac.wDate = @sLastDate AND @pIsCurMth = 'N'))
		AND (ISNULL(wCapitalAmt, 0) + ISNULL(wMthInterestAmt, 0) + ISNULL(wCreditAmt, 0) + ISNULL(wCreditCapitalAmt, 0) + ISNULL(wMasterCasinoCreditAmt, 0)) > 0
		AND (@pLineGrp ='' OR @pLineGrp IN (ma.wLineGrp,ma.wViewGrp)) --2017-05-17 R#30577 加上wLineGrp處理
	-------------------------------------------------------------
	;WITH cteLastRolling
	AS (
		--Get Agent last rolling in datetime 
		SELECT sral.wAgentCodeIn,
			MAX(ert.wInDateTime) AS wLastInDateTime
		FROM #sRespAgentList sral
		LEFT JOIN dbo.eRollTran ert
			ON ert.wAgentCodeIn = sral.wAgentCodeIn
		LEFT JOIN dbo.mSettlePeriod msp
			ON msp.wPeriodCodeIn = ert.wPeriodCodeIn
		WHERE msp.wYear + msp.wMonth = @pYearMth
		GROUP BY sral.wAgentCodeIn
		),
	cteLastContactAgentInfo
	AS (
		--Get Agent last contact datetime and count
		SELECT sral.wAgentCodeIn,
			SUM(CASE WHEN (eac.wContactMethod = 'PHONE') THEN 1 ELSE 0 END) AS wPhoneContactCount,
			SUM(CASE WHEN (eac.wContactMethod = 'MEETING') THEN 1 ELSE 0 END) AS wMeetingCount,
			MAX(eac.wContactDateTime) AS wLastContactDateTime
		FROM #sRespAgentList sral
		LEFT JOIN dbo.eAgentContact eac
			ON sral.wAgentCodeIn = eac.wAgentCodeIn
		WHERE eac.wStatus = 'A'
			AND eac.wDeptRid = @pDeptRid
			AND eac.wTeamRid = @pTeamRid
			AND eac.wContactPersonRid = @pUsrRid
		GROUP BY sral.wAgentCodeIn
		),
	cteRollingInfo
	AS (
		--Get Rolling (Cash, IOU, CNY)
		SELECT sral.wAgentCodeIn,
			SUM(CASE WHEN (ertd.wYear + ertd.wMonth) = @sPrevYearMth AND (ertdr.wRollTypeCode = 'C') THEN (ISNULL(ertdr.wRollRatio, 0) * isnull(ertd.wFxRate, 0) * isnull(ertd.wFxRateChip, 0)) ELSE 0 END) AS wPrevCashRolling,
			SUM(CASE WHEN (ertd.wYear + ertd.wMonth) = @sPrevYearMth AND (ertdr.wRollTypeCode IN ('I', 'CI')) THEN (ISNULL(ertdr.wRollRatio, 0) * isnull(ertd.wFxRate, 0) * isnull(ertd.wFxRateChip, 0)) ELSE 0 END) AS wPrevMarkerRolling,
			SUM(CASE WHEN (ertd.wYear + ertd.wMonth) = @sPrevYearMth AND (ertd.wCurrCode = 'CNY') THEN (ISNULL(ertdr.wRollRatio, 0) * isnull(ertd.wFxRate, 0) * isnull(ertd.wFxRateChip, 0)) ELSE 0 END) AS wPrevCNYRolling,
			SUM(CASE WHEN (ertd.wYear + ertd.wMonth) = @pYearMth AND (ertdr.wRollTypeCode = 'C') THEN (ISNULL(ertdr.wRollRatio, 0) * isnull(ertd.wFxRate, 0) * isnull(ertd.wFxRateChip, 0)) ELSE 0 END) AS wCurCashRolling,
			SUM(CASE WHEN (ertd.wYear + ertd.wMonth) = @pYearMth AND (ertdr.wRollTypeCode IN ('I', 'CI')) THEN (ISNULL(ertdr.wRollRatio, 0) * isnull(ertd.wFxRate, 0) * isnull(ertd.wFxRateChip, 0)) ELSE 0 END) AS wCurMarkerRolling,
			SUM(CASE WHEN (ertd.wYear + ertd.wMonth) = @pYearMth AND (ertd.wCurrCode = 'CNY') THEN (ISNULL(ertdr.wRollRatio, 0) * isnull(ertd.wFxRate, 0) * isnull(ertd.wFxRateChip, 0)) ELSE 0 END) AS wCurCNYRolling
		FROM #sRespAgentList sral
		LEFT JOIN dbo.eRollTranDtl ertd
			ON ertd.wAgentCodeIn = sral.wAgentCodeIn
		LEFT JOIN dbo.eRollTranDtlRatio ertdr
			ON ertdr.wReferRID = ertd.RowID
		WHERE (ertd.wYear + ertd.wMonth) IN (@pYearMth, @sPrevYearMth)
		GROUP BY sral.wAgentCodeIn
		),
	cteOperateRollingInfo
	AS (
		--Get Rolling (Operate)
		SELECT sral.wAgentCodeIn,
			SUM(CASE WHEN (msp.wYear + msp.wMonth) = @sPrevYearMth THEN ISNULL(eotd.wRolling, 0) * (ISNULL(eotd.wMutiplyPercentage, 0) / 100) * ISNULL(curr.wFxRate_Mth, (ISNULL(eotd.wCustFxRate, 0) / ISNULL(eotd.wCustFxRateDiv, 0))) ELSE 0 END) AS wPrevOperateRolling,
			SUM(CASE WHEN (msp.wYear + msp.wMonth) = @pYearMth THEN ISNULL(eotd.wRolling, 0) * (ISNULL(eotd.wMutiplyPercentage, 0) / 100) * ISNULL(curr.wFxRate_Mth, (ISNULL(eotd.wCustFxRate, 0) / ISNULL(eotd.wCustFxRateDiv, 0))) ELSE 0 END) AS wCurOperateRolling
		FROM #sRespAgentList sral
		LEFT JOIN dbo.eOperateTranDtl eotd
			ON eotd.wAgentCodeIn = sral.wAgentCodeIn
		LEFT JOIN dbo.mSettlePeriod msp
			ON msp.wPeriodCodeIn = eotd.wPeriodCodeIn
		LEFT JOIN #tmpCurrRate curr
			ON eotd.wCustCurrCode = curr.wCurrCode
		WHERE eotd.wStatusOperate NOT IN ('4', '9')
			AND eotd.wAgentCodeIn <> ''
			AND eotd.wRolling <> 0
			AND (msp.wYear + msp.wMonth) IN (@pYearMth, @sPrevYearMth)
		GROUP BY sral.wAgentCodeIn
		),
	cteAgentCredit
	AS (
		--Get Agent credit
		SELECT sral.wAgentCodeIn,
			ISNULL(wCapitalAmt, 0) + ISNULL(wMthInterestAmt, 0) + ISNULL(wCreditAmt, 0) + ISNULL(wCreditCapitalAmt, 0) + ISNULL(wMasterCasinoCreditAmt, 0) AS wCredit_Sum,
			ISNULL(wRealOutstanding_CAP, 0) + ISNULL(wRealOutstanding_MTH, 0) + ISNULL(wRealOutstanding_MASTER, 0) + ISNULL(wRealOutstanding_CREDIT, 0) + ISNULL(wOutstanding_IOU, 0) + ISNULL(wOutstanding_CIO, 0) + ISNULL(wOutstanding_CH, 0) + ISNULL(wRealOutstanding_F, 0) + ISNULL(wRealOutstanding_Y, 0) AS wRealOutstanding_Sum,
			ISNULL(wRealOutstanding_CAP_OD, 0) + ISNULL(wRealOutstanding_MTH_OD, 0) + ISNULL(wRealOutstanding_MASTER_OD, 0) + ISNULL(wRealOutstanding_CREDIT_OD, 0) + ISNULL(wRealOutstanding_IOU_OD, 0) + ISNULL(wRealOutstanding_CIO_OD, 0) + ISNULL(wOutstanding_CH_OD, 0) + ISNULL(wRealOutstanding_F_OD, 0) + ISNULL(wRealOutstanding_Y_OD, 0) AS wRealOutstanding_OD_Sum
		FROM #sRespAgentList sral
		LEFT JOIN dbo.mAgentCredit mac
			ON mac.wAgentCodeIn = sral.wAgentCodeIn
		WHERE mac.wType = 'LIVE'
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
		WHERE (maiop.wYear + maiop.wMonth ) = @pYearMth
		GROUP BY maiop.wAgentCodeIn ,  maiop.wYear,
		   maiop.wMonth	
	),
	cteData AS (
		SELECT sral.wAgentCodeIn,
			ma.wAgentCode_Display,
			ma.wCName AS wAgentCName,
			ISNULL(sat.wAgentype, '') AS wAgentGamblersRatio,
			clr.wLastInDateTime,
			ISNULL(clcai.wPhoneContactCount, 0) AS wPhoneContactCount,
			ISNULL(clcai.wMeetingCount, 0) AS wMeetingCount,
			clcai.wLastContactDateTime,
			ISNULL(cri.wPrevCashRolling, 0) AS wPrevCashRolling,
			ISNULL(cri.wPrevMarkerRolling, 0) AS wPrevMarkerRolling,
			ISNULL(cri.wPrevCNYRolling, 0) AS wPrevCNYRolling,
			ISNULL(cri.wCurCashRolling, 0) AS wCurCashRolling,
			ISNULL(cri.wCurMarkerRolling, 0) AS wCurMarkerRolling,
			ISNULL(cri.wCurCNYRolling, 0) AS wCurCNYRolling,
			ISNULL(cori.wPrevOperateRolling, 0) AS wPrevOperateRolling,
			ISNULL(cori.wCurOperateRolling, 0) AS wCurOperateRolling,
			ISNULL(cac.wCredit_Sum, 0) AS wCredit_Sum,			
			ISNULL(cac.wRealOutstanding_Sum, 0) AS wRealOutstanding_Sum,
			ISNULL(cac.wRealOutstanding_OD_Sum, 0) AS wRealOutstanding_OD_Sum,
			CAST(ISNULL(ap.wDateCount,0) AS INT) AS wYearMth
		FROM #sRespAgentList sral
		INNER JOIN dbo.mAgent ma
			ON ma.wAgentCodeIn = sral.wAgentCodeIn
		LEFT JOIN cteLastRolling clr
			ON clr.wAgentCodeIn = sral.wAgentCodeIn
		LEFT JOIN cteLastContactAgentInfo clcai
			ON clcai.wAgentCodeIn = sral.wAgentCodeIn
		LEFT JOIN cteRollingInfo cri
			ON cri.wAgentCodeIn = sral.wAgentCodeIn
		LEFT JOIN cteOperateRollingInfo cori
			ON cori.wAgentCodeIn = sral.wAgentCodeIn
		LEFT JOIN cteAgentCredit cac
			ON cac.wAgentCodeIn = sral.wAgentCodeIn
		LEFT JOIN #sAccountType sat
			ON sat.wAgentCodeIn = sral.wAgentCodeIn
		LEFT JOIN cteAIOPeriod ap 
			ON sral.wAgentCodeIn = ap.wAgentCodeIn
	),
	cteCnt AS (
		SELECT count(1) AS wRecordCount
		FROM cteData cd
		),
	cteNotContactCnt AS (
		SELECT count(1) AS wNotContactCount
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
           cd.wPhoneContactCount ,
           cd.wMeetingCount ,
           cd.wLastContactDateTime ,
           cd.wPrevCashRolling ,
           cd.wPrevMarkerRolling ,
           cd.wPrevCNYRolling ,
           cd.wCurCashRolling ,
           cd.wCurMarkerRolling ,
           cd.wCurCNYRolling ,
           cd.wPrevOperateRolling ,
           cd.wCurOperateRolling ,
           cd.wCredit_Sum ,
           cd.wRealOutstanding_Sum ,
           cd.wRealOutstanding_OD_Sum,
		   cd.wYearMth,
		   cc.wRecordCount,
		   cncc.wNotContactCount
	FROM cteData cd,
		cteCnt cc,
		cteNotContactCnt cncc
	ORDER BY 
		(CASE WHEN cd.wLastContactDateTime IS NULL THEN 0 ELSE 1 END) DESC,
		-- R#32982 (OP#8146)市場部代理管理修改-排序  20170626
		CASE WHEN CHARINDEX('|wLastContactDateCountStr_DESC|', @pSort) = 1 THEN cd.wLastContactDateTime END ,--wLastContactDateCountStr = 當前時間-wLastContactDateTime,所以DESC與ASC相反
		CASE WHEN CHARINDEX('|wLastContactDateCountStr|', @pSort) = 1 THEN cd.wLastContactDateTime END DESC,

		CASE WHEN CHARINDEX('|wLastInDateCountStr_DESC|', @pSort) = 1 THEN cd.wLastInDateTime END ,--wLastInDateCountStr = 當前時間-wLastInDateTime,所以DESC與ASC相反
		CASE WHEN CHARINDEX('|wLastInDateCountStr|', @pSort) = 1 THEN cd.wLastInDateTime END DESC,

		CASE WHEN CHARINDEX('|wCurMarkerRolling_DESC|', @pSort) = 1 THEN cd.wCurMarkerRolling END DESC,
		CASE WHEN CHARINDEX('|wCurMarkerRolling|', @pSort) = 1 THEN cd.wCurMarkerRolling END ,
		
		CASE WHEN CHARINDEX('|wCurTotRollinAmt_DESC|', @pSort) = 1 THEN (wCurCashRolling + wCurMarkerRolling  + wCurCNYRolling+ wCurOperateRolling) END DESC,
		CASE WHEN CHARINDEX('|wCurTotRollinAmt|', @pSort) = 1 THEN (wCurCashRolling + wCurMarkerRolling  + wCurCNYRolling+ wCurOperateRolling) END ,
		
		CASE WHEN CHARINDEX('|wYearMth_DESC|', @pSort) = 1 THEN cd.wYearMth END DESC,
		CASE WHEN CHARINDEX('|wYearMth|', @pSort) = 1 THEN cd.wYearMth END ,

		cd.wAgentCodeIn OFFSET @pPageSize * (@pPageNum - 1) ROWS
		FETCH NEXT @pPageSize ROWS ONLY

	-------------------------------------------------------------
	IF OBJECT_ID('tempdb..#sAccountType') IS NOT NULL
		DROP TABLE #sAccountType
	IF OBJECT_ID('tempdb..#tmpCurrRate') IS NOT NULL
		DROP TABLE #tmpCurrRate
	IF OBJECT_ID('tempdb..#sRespAgentList') IS NOT NULL
		DROP TABLE #sRespAgentList

END



GO



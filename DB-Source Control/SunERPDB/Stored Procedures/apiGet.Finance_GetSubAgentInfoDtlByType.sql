SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[Finance_GetSubAgentInfoDtlByType]
(
	/*
       Finance App
	   4.12 Get Sub Agent Info Dtl By Type 下線管理-下線貸款/下線轉碼/下線收益(詳情)


	   EXEC [apiGet].[Finance_GetSubAgentInfoDtlByType] '10000000015857','COMM','HKD'

	   EXEC [apiGet].[Finance_GetSubAgentInfoDtlByType] '1000031235','MARKER','CNY'
	   EXEC [apiGet].[Finance_GetSubAgentInfoDtlByType] '1000031235','ROLLING','CNY'
	   EXEC [apiGet].[Finance_GetSubAgentInfoDtlByType] '1000031235','COMM','CNY'
	*/
    @pAgentCodeIn VARCHAR(14),
	@pShowType VARCHAR(10), --類型(MARKER(下線貸款)/ROLLING(下線轉碼),COMM(下線收益))
	@pCurrCode VARCHAR(3),
	@pAppType VARCHAR(20)=''  
)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	DECLARE @sRtnList TABLE( 
		AgentCodeIn VARCHAR(14),
		AgentCode_Display NVARCHAR(30),
		AgentCName NVARCHAR(50),
		TotalAmount NUMERIC(18,4) NOT NULL, --總金額
		SelfAmount NUMERIC(18,4) NOT NULL, --本人金額
		SubDirectDownCount INT NOT NULL, --直接下線人數
		SubAmount NUMERIC(18,4) NOT NULL, --下線金額
		AmountAPlay	NUMERIC(18,4) NOT NULL, --金額A數(pShowType=ROLLING(下線轉碼)才有)
		AmountBPlay	NUMERIC(18,4) NOT NULL --金額A數(pShowType=ROLLING(下線轉碼)才有)
	)

	--FOR DBML 
	
	  --SELECT * FROM @sRtnList
	  --RETURN
	

	DECLARE @sAgentCodeIn VARCHAR(14),
			@sYearMth VARCHAR(6),
			@sCutOffDate DATETIME;

	--------------------------------------------------------------------------------------------------------------------

	SET @sAgentCodeIn = @pAgentCodeIn
	SET @sCutOffDate = CONVERT(DATE, GETDATE());

	SELECT @sYearMth = MAX(msp.wYear + msp.wMonth)
	FROM Rollsmary.dbo.mSettlePeriod msp
	WHERE GETDATE() BETWEEN msp.wStartDateTime AND msp.wEndDateTime

	IF @sYearMth IS NULL
	BEGIN
		SET @sYearMth = CONVERT(VARCHAR(4), YEAR(@sCutOffDate)) + RIGHT('0' + CAST(MONTH(@sCutOffDate) AS VARCHAR(2)), 2);
	END

	--------------------------------------------------------------------------------------------------------------------

	DECLARE @sAgentCode NVARCHAR(20),
		    @sType		VARCHAR(10);

	SELECT @sAgentCode = ma.wAgentCode, @sType = ma.wType
	FROM Rollsmary.dbo.mAgent ma
	WHERE ma.wAgentCodeIn = @sAgentCodeIn

	IF @sType <> 'AGENT'
	BEGIN
		SELECT @sAgentCodeIn = ma.wAgentCodeIn
		FROM Rollsmary.dbo.mAgent ma
		WHERE ma.wAgentCode = @sAgentCode AND
			  ma.wType = 'AGENT' AND
			  ma.wStatus = 'A'
	END

	--------------------------------------------------------------------------------------------------------------------
	CREATE TABLE #sSubAgentList(
		AgentCodeIn VARCHAR(14),
		LvlAgentCodeIn VARCHAR(14),
		UpLvlAgentCodeIn VARCHAR(14),
		AgentCode_Display NVARCHAR(30),
		AgentCName NVARCHAR(50)
	)
	CREATE INDEX index_AgentCodeIn ON #sSubAgentList(AgentCodeIn)

	--當前戶口和直接下線戶口 的 所有下線
	CREATE TABLE #sSelfAndDirectDownSubAgentList(
		AgentCodeIn VARCHAR(14),
		LvlAgentCodeIn VARCHAR(14),
		UpLvlAgentCodeIn VARCHAR(14),
		AgentCode_Display NVARCHAR(30),
		AgentCName NVARCHAR(50)
	)
	CREATE INDEX index_AgentCodeIn ON #sSelfAndDirectDownSubAgentList(AgentCodeIn)
	
	INSERT INTO #sSubAgentList
	(
	    AgentCodeIn,
	    LvlAgentCodeIn,
	    UpLvlAgentCodeIn,
	    AgentCode_Display,
	    AgentCName
	)
	SELECT mal.wAgentCodeIn, 
		   mal.wLvlAgentCodeIn, 
		   ma.wUpLvlAgentCodeIn, 
		   ma.wAgentCode_Display, 
		   ma.wCName
	FROM Rollsmary.dbo.mAgentLevel mal 
	INNER JOIN Rollsmary.dbo.mAgent ma ON ma.wAgentCodeIn = mal.wAgentCodeIn
	WHERE mal.wLvlAgentCodeIn = @sAgentCodeIn AND
		  (
			mal.wEffectYearMth <= @sYearMth AND --舊版有去掉YearMth的判斷，暫時跟[apiGet].[UEApps_GetAgentMarkerSummary]統一，要住先
			(mal.wExpireYearMth ='' OR mal.wExpireYearMth >= @sYearMth)
		  )

	--獲取戶口的所有下線
	;WITH cteSelfAndDirectDownAgentList AS(
		--獲取戶口和直接下線
		SELECT ssal.AgentCodeIn
		FROM #sSubAgentList ssal
		WHERE (ssal.AgentCodeIn = @sAgentCodeIn OR ssal.UpLvlAgentCodeIn = @sAgentCodeIn)
	),cteSelfAndDirectDownSubAgentList AS(
		--獲取戶口和直接下線的下線
		SELECT mal.wAgentCodeIn, mal.wLvlAgentCodeIn, ma.wUpLvlAgentCodeIn, ma.wAgentCode_Display, ma.wCName
		FROM cteSelfAndDirectDownAgentList cl
		INNER JOIN Rollsmary.dbo.mAgentLevel mal ON mal.wLvlAgentCodeIn = cl.AgentCodeIn
		INNER JOIN Rollsmary.dbo.mAgent ma ON ma.wAgentCodeIn = mal.wAgentCodeIn 
		WHERE (
				mal.wEffectYearMth <= @sYearMth AND --舊版有去掉YearMth的判斷，暫時跟[apiGet].[UEApps_GetAgentMarkerSummary]統一，要住先
				(mal.wExpireYearMth ='' OR mal.wExpireYearMth >= @sYearMth)
			  ) AND
			  mal.wAgentCodeIn IN (SELECT AgentCodeIn FROM #sSubAgentList)
	)
	INSERT INTO #sSelfAndDirectDownSubAgentList
	(
	    AgentCodeIn,
	    LvlAgentCodeIn,
	    UpLvlAgentCodeIn,
	    AgentCode_Display,
	    AgentCName
	)
	SELECT cl.wAgentCodeIn, cl.wLvlAgentCodeIn, cl.wUpLvlAgentCodeIn, cl.wAgentCode_Display, cl.wCName
	FROM cteSelfAndDirectDownSubAgentList cl

	--戶口和直接下線
	INSERT INTO @sRtnList
	(
	    AgentCodeIn,
	    AgentCode_Display,
	    AgentCName,
	    TotalAmount,
	    SelfAmount,
	    SubDirectDownCount,
	    SubAmount,
	    AmountAPlay,
	    AmountBPlay
	)
	SELECT ssal.AgentCodeIn,
		   ssal.AgentCode_Display,
		   ssal.AgentCName,
		   0,
		   0,
		   0,
		   0,
		   0,
		   0
	FROM #sSubAgentList ssal
	WHERE (ssal.AgentCodeIn = @sAgentCodeIn OR ssal.UpLvlAgentCodeIn = @sAgentCodeIn)

	--更新直接下線人數
	;WITH cteSubDirectDownAgentCount AS(
		SELECT srl.AgentCodeIn, COUNT(1) AS SubDirectDownAgentCount
		FROM #sSubAgentList ssal
		INNER JOIN @sRtnList srl ON srl.AgentCodeIn = ssal.UpLvlAgentCodeIn
		GROUP BY srl.AgentCodeIn
	)
	UPDATE srl
	SET srl.SubDirectDownCount = csddac.SubDirectDownAgentCount
	FROM @sRtnList srl
	INNER JOIN cteSubDirectDownAgentCount csddac ON csddac.AgentCodeIn = srl.AgentCodeIn

	--------------------------------------------------------------------------------------------------------------------
	
	IF @pShowType = 'MARKER' --下線貸款
	BEGIN
		;WITH cteIOU AS(
			SELECT ssal.AgentCodeIn, SUM(ISNULL(e.wAmount,0) - ISNULL(e.wTotSetAmt,0)) AS IOU
			FROM Rollsmary.dbo.eIOUTran e
			INNER JOIN #sSubAgentList ssal ON e.wAgentCodeIn = ssal.AgentCodeIn
			WHERE e.wTranType IN ('SO','IO','CIO') AND
				  CONVERT(DATE, ISNULL(e.wCheckOutDateTime, e.wCurDateTime)) <= @sCutOffDate AND
				  (
					 e.wStatus = 'O' OR
					 CONVERT(DATE, e.wLastSettleDate) > @sCutOffDate		
				  ) AND
				  e.wCurrCode = @pCurrCode
			GROUP BY ssal.AgentCodeIn

			UNION ALL

			SELECT ssal.AgentCodeIn, SUM(ISNULL(e.wAmount,0) - ISNULL(e.wTotSetAmt,0)) AS IOU
			FROM Rollsmary.dbo.eSpecialIOUTran e 
			INNER JOIN #sSubAgentList ssal ON e.wAgentCodeIn = ssal.AgentCodeIn 
			WHERE e.wTranType IN ('SO','IO','CIO') AND
				  CONVERT(DATE, ISNULL(e.wCheckOutDateTime, e.wCurDateTime)) <= @sCutOffDate AND
				  (
					 e.wStatus = 'O' OR
					 CONVERT(DATE, e.wLastSettleDate) > @sCutOffDate		
				  ) AND
				  e.wCurrCode = @pCurrCode
			GROUP BY ssal.AgentCodeIn
		),cteTotalIOU AS(
			SELECT ci.AgentCodeIn, SUM(ci.IOU) AS IOU
			FROM cteIOU ci
			GROUP BY ci.AgentCodeIn
		),cteSelfAndDirectDownSubAgentAmount AS(
			SELECT sal.LvlAgentCodeIn, 
				   SUM(cti.IOU) AS TotalAmount,
				   SUM(IIF(sal.AgentCodeIn = sal.LvlAgentCodeIn,cti.IOU,0)) AS SelfAmount,
				   SUM(IIF(sal.AgentCodeIn <> sal.LvlAgentCodeIn,cti.IOU,0)) AS SubAmount
 			FROM #sSelfAndDirectDownSubAgentList sal
			INNER JOIN cteTotalIOU cti ON cti.AgentCodeIn = sal.AgentCodeIn
			GROUP BY sal.LvlAgentCodeIn
		)
		UPDATE srl
		SET srl.TotalAmount = ca.TotalAmount,
			srl.SelfAmount = ca.SelfAmount,
			srl.SubAmount = ca.SubAmount
        FROM @sRtnList srl
		INNER JOIN cteSelfAndDirectDownSubAgentAmount ca ON ca.LvlAgentCodeIn = srl.AgentCodeIn
	END
	ELSE IF @pShowType = 'ROLLING' --下線轉碼
	BEGIN
		;WITH cteRolling AS (
			SELECT ssal.AgentCodeIn, 
				   SUM(mabrm.wRollingAPlay) AS wRollingAPlay,
				   SUM(mabrm.wRollingBPlay) AS wRollingBPlay,
				   SUM(mabrm.wRollingAPlay + mabrm.wRollingBPlay) AS wRolling
			FROM Rollsmary.dbo.mAgentBalRollingMonth mabrm
			INNER JOIN #sSubAgentList ssal ON ssal.AgentCodeIn = mabrm.wAgentCodeIn
			WHERE mabrm.wCurrCode = @pCurrCode
			GROUP BY ssal.AgentCodeIn
		),cteSelfAndDirectDownSubAgentAmount AS(
			SELECT sal.LvlAgentCodeIn,
				   SUM(cr.wRolling) AS TotalAmount,
				   SUM(IIF(sal.AgentCodeIn = sal.LvlAgentCodeIn,cr.wRolling,0)) AS SelfAmount,
				   SUM(IIF(sal.AgentCodeIn <> sal.LvlAgentCodeIn,cr.wRolling,0)) AS SubAmount,
				   SUM(cr.wRollingAPlay) AS AmountAPlay,
				   SUM(cr.wRollingBPlay) AS AmountBPlay
			FROM #sSelfAndDirectDownSubAgentList sal
			INNER JOIN cteRolling cr ON cr.AgentCodeIn = sal.AgentCodeIn
			GROUP BY sal.LvlAgentCodeIn
		)
		UPDATE srl
		SET srl.TotalAmount = ca.TotalAmount,
			srl.SelfAmount = ca.SelfAmount,
			srl.SubAmount = ca.SubAmount,
			srl.AmountAPlay = ca.AmountAPlay,
			srl.AmountBPlay = ca.AmountBPlay
        FROM @sRtnList srl
		INNER JOIN cteSelfAndDirectDownSubAgentAmount ca ON ca.LvlAgentCodeIn = srl.AgentCodeIn
	END
	ELSE IF @pShowType = 'COMM'
	BEGIN
		-- 參考sp:[spq].[GetAgentPointExp_V2]，積分,佣金,消費的匯率要跟查數易那邊積分概況的平均匯率
		-- New Temp Table For #sCurrList
		CREATE TABLE #sTmpCurrList
		(
			wTableType VARCHAR(10) ,
			wCurr VARCHAR(3) ,
			wCName NVARCHAR(20) ,
			wEName NVARCHAR(20) ,
			wFxRate NUMERIC(12, 6) DEFAULT 0 ,
			wFxRateDivide NUMERIC(12, 6) DEFAULT 0 ,
			wFxRateDaily NUMERIC(12, 6) DEFAULT 0 ,
			wFxRateDivideDaily NUMERIC(12, 6) DEFAULT 0 ,
			wGlobalPointFxRate NUMERIC(12, 6) DEFAULT 0 ,
			wToCurr VARCHAR(3)
		);

		CREATE TABLE #sSettleCurrList
		(
			wYearMth VARCHAR(6) ,
			wType VARCHAR(10) ,
			wCurrCode VARCHAR(3) ,
			wToCurrCode VARCHAR(3) ,
			wFxRate NUMERIC(12, 6) DEFAULT 0 ,
			wFxRateDivide NUMERIC(12, 6) DEFAULT 0 ,
			wFxRateDaily NUMERIC(12, 6) DEFAULT 0 ,
			wFxRateDivideDaily NUMERIC(12, 6) DEFAULT 0
		);

		INSERT INTO #sSettleCurrList
		(   wYearMth ,
			wType ,
			wCurrCode ,
			wToCurrCode ,
			wFxRate ,
			wFxRateDivide ,
			wFxRateDaily ,
			wFxRateDivideDaily
		)
		EXEC [Rollsmary].[spq].[GetMthEndCurrList] @sYearMth;
	
		INSERT INTO #sTmpCurrList
		(	wTableType ,
			wCurr ,
			wFxRate ,
			wFxRateDivide ,
			wFxRateDaily ,
			wFxRateDivideDaily ,
			wToCurr
		)
		SELECT  sscl.wType ,
				sscl.wCurrCode ,
				sscl.wFxRate ,
				sscl.wFxRateDivide ,
				sscl.wFxRateDaily ,
				sscl.wFxRateDivideDaily ,
				sscl.wToCurrCode
		FROM #sSettleCurrList sscl
	
		--- Create FxRate which Same Currency of From/To		
		; WITH cteCurr AS (
			SELECT  wCurr AS wCurr ,
					wCurr AS wToCurr
			FROM #sTmpCurrList
			GROUP BY wCurr
		)
		INSERT INTO #sTmpCurrList
		(	wTableType ,
			wCurr ,
			wFxRate ,
			wFxRateDivide ,
			wFxRateDaily ,
			wFxRateDivideDaily ,
			wToCurr
		)
		SELECT '' AS wTableType ,
			   c.wCurr ,
			   1 ,
			   1 ,
			   1 ,
			   1 ,
			   c.wToCurr
		FROM cteCurr c
		LEFT JOIN #sTmpCurrList cu ON cu.wCurr = c.wCurr AND cu.wToCurr = c.wToCurr
		WHERE cu.wCurr IS NULL;

		--- if RMB Use wFxRateDivide, others use wFxRate
		UPDATE #sTmpCurrList
		SET wFxRate = ISNULL(wFxRate, 1) ,
			wFxRateDivide = ISNULL(wFxRateDivide, 1);

		--下線收益只需要拿本月的
		CREATE TABLE #sLocalCommRtnList
		(	
			wSeqNo INT,
			wCompNo INT,
			wCompCName NVARCHAR(30),
			wAgentCode NVARCHAR(20),
    		wAgentCodeIn VARCHAR(14),
			wAgentCName NVARCHAR(30),
			wLvlAgentCode VARCHAR(14),
			wLvlAgentCodeIn VARCHAR(14),
			wLvlAgentCName NVARCHAR(30),
			wOrgCurrCode VARCHAR(6),
			wRolling NUMERIC(22,4) DEFAULT 0,
			wComm NUMERIC(18,4) DEFAULT 0,
			wDrinkShare NUMERIC(18,4) DEFAULT 0,
			wDrinkNonShare NUMERIC(18,4) DEFAULT 0,
			wType NVARCHAR(2)
		);

		INSERT INTO #sLocalCommRtnList (wSeqNo,	wCompNo, wCompCName, wAgentCode, wAgentCodeIn, wAgentCName,	wLvlAgentCode,
										wLvlAgentCodeIn, wLvlAgentCName, wOrgCurrCode, wRolling, wComm, wDrinkShare, wDrinkNonShare, wType)
		EXEC Rollsmary.spq.GetAgentCommDrinkDtl_AgentLine 0, @sYearMth, @sAgentCodeIn, '', '', '', '', ''

		;WITH cteComm AS(
			SELECT ssal.AgentCodeIn, SUM(slcrl.wComm) AS wComm
			FROM #sLocalCommRtnList slcrl
			INNER JOIN #sSubAgentList ssal ON ssal.AgentCodeIn = slcrl.wAgentCodeIn
			WHERE slcrl.wOrgCurrCode = @pCurrCode
			GROUP BY ssal.AgentCodeIn
		),cteSelfAndDirectDownSubAgentAmount AS(
			SELECT sal.LvlAgentCodeIn, 
				   SUM(cc.wComm) AS TotalAmount,
				   SUM(IIF(sal.AgentCodeIn = sal.LvlAgentCodeIn,cc.wComm,0)) AS SelfAmount,
				   SUM(IIF(sal.AgentCodeIn <> sal.LvlAgentCodeIn,cc.wComm,0)) AS SubAmount
 			FROM #sSelfAndDirectDownSubAgentList sal
			INNER JOIN cteComm cc ON cc.AgentCodeIn = sal.AgentCodeIn
			GROUP BY sal.LvlAgentCodeIn
		)
		UPDATE srl
		SET srl.TotalAmount = ca.TotalAmount,
			srl.SelfAmount = ca.SelfAmount,
			srl.SubAmount = ca.SubAmount
        FROM @sRtnList srl
		INNER JOIN cteSelfAndDirectDownSubAgentAmount ca ON ca.LvlAgentCodeIn = srl.AgentCodeIn
	END
	
	SELECT *
	FROM @sRtnList

	IF OBJECT_ID('tempdb..#sSubAgentList') IS NOT NULL
		DROP TABLE #sSubAgentList

	IF OBJECT_ID('tempdb..#sSelfAndDirectDownSubAgentList') IS NOT NULL
		DROP TABLE #sSelfAndDirectDownSubAgentList
	
	IF OBJECT_ID('tempdb..#sIOU') IS NOT NULL
		DROP TABLE #sIOU

	IF OBJECT_ID('tempdb..#sLocalCommRtnList') IS NOT NULL
		DROP TABLE #sLocalCommRtnList

	IF OBJECT_ID('tempdb..#sTmpCurrList') IS NOT NULL
		DROP TABLE #sTmpCurrList

	IF OBJECT_ID('tempdb..#sSettleCurrList') IS NOT NULL
		DROP TABLE #sSettleCurrList

END




GO

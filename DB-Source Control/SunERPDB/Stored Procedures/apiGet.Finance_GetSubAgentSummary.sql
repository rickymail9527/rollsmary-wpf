SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[Finance_GetSubAgentSummary]
(
    @pAgentCodeIn VARCHAR(14),
	@pAppType VARCHAR(20)='' 
	/*
		Finance App
		4.14 Get Sub Agent Summary 下線管理-概覽

		EXEC [apiGet].[Finance_GetSubAgentSummary]  '1000010180'
	*/
)
AS

BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	DECLARE  @sRtnLst AS TABLE
	 ( 
	    AgentCodeIn VARCHAR(14),
	    SubDirectDownCount INT NOT NULL,          -- 直屬下線人數
		SubTotalCount INT NOT NULL,			     -- 合共下線人數
		IouAmountHKD NUMERIC(18,4) NOT NULL,      -- 下線貸款(折算HKD)
		RollingAPlayHKD NUMERIC(18,4) NOT NULL,   -- 下線轉碼A數(折算HKD)
		RollingBPlayHKD NUMERIC(18,4) NOT NULL, -- 下線轉碼B數(折算HKD)
		CommHKD NUMERIC(18,4) NOT NULL,           -- 下線收益(折算HKD)
		DrinkShareAmtHKD NUMERIC(18,4) NOT NULL,  -- 下線共通積分(折算HKD)
		DrinkNonShareAmtHKD NUMERIC(18,4) NOT NULL  -- 下線永利積分(折算HKD)
	);

	--FOR DBML 
	 
	--Select * from @sRtnLst
	-- RETURN
	
	
	----------CREATE TABLE  --------------
	CREATE TABLE #sRtnDataFinanceApps_GetSubAgentSummary
	 (  
	    AgentCodeIn VARCHAR(14),
	    SubDirectDownCount INT NOT NULL,          -- 直屬下線人數
		SubTotalCount INT NOT NULL,			     -- 合共下線人數
		IouAmountHKD NUMERIC(18,4) NOT NULL,      -- 下線貸款(折算HKD)
		RollingAPlayHKD NUMERIC(18,4) NOT NULL,   -- 下線轉碼A數(折算HKD)
		RollingBPlayHKD NUMERIC(18,4) NOT NULL, -- 下線轉碼B數(折算HKD)
		CommHKD NUMERIC(18,4) NOT NULL,         -- 下線收益(折算HKD)
		DrinkShareAmtHKD NUMERIC(18,4) NOT NULL,  -- 下線共通積分(折算HKD)
		DrinkNonShareAmtHKD NUMERIC(18,4) NOT NULL  -- 下線永利積分(折算HKD)
      )

	CREATE TABLE #sAgentLevelInfo
	(
		wLevel			INT,
		wAgentCodeIn	VARCHAR(14),
		wAgentLevel		INT,
		wAgentCodeIn_Up	VARCHAR(14), 
		wAgentLevel_Up	INT, 
		wDirectDownLine	INT,
		wTotalDownLine	INT
	)

	CREATE TABLE #sIOU (	
	wAgentCodeIn VARCHAR(14)
		,wAgentCode NVARCHAR(40)
		,wAgentCode_Display NVARCHAR(60)
		,wCName NVARCHAR(60)
		,wAgentLevel INT
		,wIsDirectCreditAcc CHAR(1)
		
		,wUpLvlAgentCodeIn VARCHAR(14)
		,wUpLvlAgentCode_Display NVARCHAR(60)
		,wUpLvlCName NVARCHAR(60)

		,wURemark VARCHAR(20)

		,wCreditAmt NUMERIC(18,4)
		,wCapitalAmt NUMERIC(18,4)
		,wMthInterestAmt NUMERIC(18,4)	
		,wCreditCapitalAmt NUMERIC(18,4)
		,wCashLoanAmt NUMERIC(18,4)
		,wMasterCasinoCreditAmt NUMERIC(18,4)
		,wEXPCreditAmt NUMERIC(18,4)
		,wTTLEXPCreditAmt NUMERIC(18,4)
		,wCreditAmtYellow NUMERIC(18,4)
		,wCreditAmtForeign NUMERIC(18,4)
		,wPokerCreditAmt NUMERIC(18,4)

		,wFreezeAmt NUMERIC(18,4)
		,wTTLFreezeAmt NUMERIC(18,4)

		--凍M(自己)
		,wIOUFreezeAmt NUMERIC(18,4)
		,wIOUFreezeAmt_OD NUMERIC(18,4)
		
		--凍M(下線)
		,wTTLIOUFreezeAmt NUMERIC(18,4)
		,wTTLIOUFreezeAmt_OD NUMERIC(18,4)

		--個人 未扣凍M 借貸
		,wOutstanding_CAP NUMERIC(18,4)
		,wOutstanding_MTH NUMERIC(18,4)
		,wOutstanding_MASTER NUMERIC(18,4)
		,wOutstanding_CREDIT NUMERIC(18,4)
		,wOutstanding_IOU NUMERIC(18,4)
		,wOutstanding_CIO NUMERIC(18,4)
		,wOutstanding_CH NUMERIC(18,4)
		,wOutstanding_Y NUMERIC(18,4)
		,wOutstanding_Y_loan NUMERIC(18,4)
		,wOutstanding_Y_Store NUMERIC(18,4)
		,wOutstanding_Y_NSettle NUMERIC(18,4)
		,wOutstanding_F NUMERIC(18,4)
		,wOutstanding_F_loan NUMERIC(18,4)
		,wOutstanding_F_Store NUMERIC(18,4)
		,wOutstanding_F_NSettle NUMERIC(18,4)
		,wOutstanding_POKER NUMERIC(18,4)

		--個人 未扣凍M 借貸 -- 未過期
		,wOutstanding_CAP_N NUMERIC(18,4)
		,wOutstanding_MTH_N NUMERIC(18,4)
		,wOutstanding_MASTER_N NUMERIC(18,4)
		,wOutstanding_CREDIT_N NUMERIC(18,4)
		,wOutstanding_IOU_N NUMERIC(18,4)
		,wOutstanding_CIO_N NUMERIC(18,4)
		,wOutstanding_CH_N NUMERIC(18,4)
		,wOutstanding_Y_N NUMERIC(18,4)
		,wOutstanding_Y_N_loan NUMERIC(18,4)
		,wOutstanding_F_N NUMERIC(18,4)
		,wOutstanding_F_N_loan NUMERIC(18,4)
		,wOutstanding_POKER_N NUMERIC(18,4)

		--個人 未扣凍M 借貸 -- 已過期
		,wOutstanding_CAP_OD NUMERIC(18,4)
		,wOutstanding_MTH_OD NUMERIC(18,4)
		,wOutstanding_MASTER_OD NUMERIC(18,4)
		,wOutstanding_CREDIT_OD NUMERIC(18,4)
		,wOutstanding_IOU_OD NUMERIC(18,4)
		,wOutstanding_CIO_OD NUMERIC(18,4)
		,wOutstanding_CH_OD NUMERIC(18,4)
		,wOutstanding_Y_OD NUMERIC(18,4)
		,wOutstanding_Y_OD_loan NUMERIC(18,4)
		,wOutstanding_F_OD NUMERIC(18,4)
		,wOutstanding_F_OD_loan NUMERIC(18,4)
		,wOutstanding_POKER_OD NUMERIC(18,4)

	----------------------------------------------------------------------

		--連下線 總 借貸
		,wTTLOutstanding_CAP NUMERIC(18,4)
		,wTTLOutstanding_MTH NUMERIC(18,4)
		,wTTLOutstanding_MASTER NUMERIC(18,4)
		,wTTLOutstanding_CREDIT NUMERIC(18,4)
		,wTTLOutstanding_IOU NUMERIC(18,4)
		,wTTLOutstanding_CIO NUMERIC(18,4)
		,wTTLOutstanding_CH NUMERIC(18,4)
		,wTTLOutstanding_Y NUMERIC(18,4)
		,wTTLOutstanding_Y_loan NUMERIC(18,4)
		,wTTLOutstanding_Y_Store NUMERIC(18,4)
		,wTTLOutstanding_Y_NSettle NUMERIC(18,4)
		,wTTLOutstanding_F NUMERIC(18,4)
		,wTTLOutstanding_F_loan NUMERIC(18,4)
		,wTTLOutstanding_F_Store NUMERIC(18,4)
		,wTTLOutstanding_F_NSettle NUMERIC(18,4)
		,wTTLOutstanding_POKER NUMERIC(18,4)
	
		--連下線 總 借貸 -- 未過期
		,wTTLOutstanding_CAP_N NUMERIC(18,4)
		,wTTLOutstanding_MTH_N NUMERIC(18,4)
		,wTTLOutstanding_MASTER_N NUMERIC(18,4)
		,wTTLOutstanding_CREDIT_N NUMERIC(18,4)
		,wTTLOutstanding_IOU_N NUMERIC(18,4)
		,wTTLOutstanding_CIO_N NUMERIC(18,4)
		,wTTLOutstanding_CH_N NUMERIC(18,4)
		,wTTLOutstanding_Y_N NUMERIC(18,4)
		,wTTLOutstanding_Y_N_loan NUMERIC(18,4)
		,wTTLOutstanding_F_N NUMERIC(18,4)
		,wTTLOutstanding_F_N_loan NUMERIC(18,4)
		,wTTLOutstanding_POKER_N NUMERIC(18,4)

		--連下線 總 借貸 -- 已過期
		,wTTLOutstanding_CAP_OD NUMERIC(18,4)
		,wTTLOutstanding_MTH_OD NUMERIC(18,4)
		,wTTLOutstanding_MASTER_OD NUMERIC(18,4)
		,wTTLOutstanding_CREDIT_OD NUMERIC(18,4)
		,wTTLOutstanding_IOU_OD NUMERIC(18,4)
		,wTTLOutstanding_CIO_OD NUMERIC(18,4)
		,wTTLOutstanding_CH_OD NUMERIC(18,4)
		,wTTLOutstanding_Y_OD NUMERIC(18,4)
		,wTTLOutstanding_Y_OD_loan NUMERIC(18,4)
		,wTTLOutstanding_F_OD NUMERIC(18,4)
		,wTTLOutstanding_F_OD_loan NUMERIC(18,4)
		,wTTLOutstanding_POKER_OD NUMERIC(18,4)

	----------------------------------------------------------------------

		--連下線 已扣凍M 借貸
		,wRealOutstanding_CAP NUMERIC(18,4)
		,wRealOutstanding_MTH NUMERIC(18,4)
		,wRealOutstanding_MASTER NUMERIC(18,4)
		,wRealOutstanding_CREDIT NUMERIC(18,4)
		,wRealOutstanding_IOU NUMERIC(18,4)
		,wRealOutstanding_CIO NUMERIC(18,4)
		,wRealOutstanding_CH NUMERIC(18,4)
		,wRealOutstanding_Y NUMERIC(18,4)
		,wRealOutstanding_F NUMERIC(18,4)
		,wRealOutstanding_POKER NUMERIC(18,4)
	
		--連下線 已扣凍M 借貸 -- 未過期
		,wRealOutstanding_CAP_N NUMERIC(18,4)
		,wRealOutstanding_MTH_N NUMERIC(18,4)
		,wRealOutstanding_MASTER_N NUMERIC(18,4)
		,wRealOutstanding_CREDIT_N NUMERIC(18,4)
		,wRealOutstanding_IOU_N NUMERIC(18,4)
		,wRealOutstanding_CIO_N NUMERIC(18,4)
		,wRealOutstanding_CH_N NUMERIC(18,4)
		,wRealOutstanding_Y_N NUMERIC(18,4)
		,wRealOutstanding_F_N NUMERIC(18,4)
		,wRealOutstanding_POKER_N NUMERIC(18,4)

		--連下線 已扣凍M 借貸 -- 已過期
		,wRealOutstanding_CAP_OD NUMERIC(18,4)
		,wRealOutstanding_MTH_OD NUMERIC(18,4)
		,wRealOutstanding_MASTER_OD NUMERIC(18,4)
		,wRealOutstanding_CREDIT_OD NUMERIC(18,4)
		,wRealOutstanding_IOU_OD NUMERIC(18,4)
		,wRealOutstanding_CIO_OD NUMERIC(18,4)
		,wRealOutstanding_CH_OD NUMERIC(18,4)
		,wRealOutstanding_Y_OD NUMERIC(18,4)
		,wRealOutstanding_F_OD NUMERIC(18,4)
		,wRealOutstanding_POKER_OD NUMERIC(18,4)

		----------------------------------------------------------------------

		--罰息
		,wIOUPenalty NUMERIC(18,4)
		,wIOUPenalty_Y NUMERIC(18,4)
		,wIOUPenalty_F NUMERIC(18,4)

		,wTTLIOUPenalty NUMERIC(18,4)
		,wTTLIOUPenalty_Y NUMERIC(18,4)
		,wTTLIOUPenalty_F NUMERIC(18,4)
		
	　　,wIOUPenalty_CH NUMERIC(18,4)
	　　,wTTLIOUPenalty_CH NUMERIC(18,4)
	　　,wIOUPenalty_CH_ExpiryDate DATE

		,wDnLvlAgentCodeIn VARCHAR(14)

		,UNIQUE (wAgentCodeIn ASC,wAgentLevel ASC)
	)

	CREATE TABLE #sRoll 
	(
	   wAgentCodeIn VARCHAR(14),  
	   wRollingAPlayHKD NUMERIC(18,4),
	   wRollingBPlayHKD NUMERIC(18,4)
	)

	CREATE TABLE #sComm(
	   wAgentCodeIn VARCHAR(14),
	   wCommAmtHKD NUMERIC(18,4),
	   wDrinkShareAmtHKD NUMERIC(18,4),
	   wDrinkNonShareAmtHKD NUMERIC(18,4)
	)

	--轉碼 匯率
	CREATE TABLE #tmpCurrRate
	(
		wCurrCode VARCHAR(3),
		wCName NVARCHAR(30),
		wEName VARCHAR(30),
		wFxRate NUMERIC(18,6),
		wFxRateDivide NUMERIC(18,6),
		wFxRate_Mth NUMERIC(18,6),
		wFxRateDivide_Mth NUMERIC(18,6),
		wToCurrCode VARCHAR(3),
		wCurrCodeAvailable CHAR(1)
	)
	--佣金 匯率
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
	----------CREATE TABLE END --------------------------
    DECLARE @sAgentCodeIn varchar(14),
	        @sAgentCode NVARCHAR(20) ,
			@sType VARCHAR(10),

			@sCurLevel INT,	
	        @sYearMth VARCHAR(6),
			@sCutOffDate DATETIME = CONVERT(DATE, GETDATE()),

			@sIOUAmtHKD NUMERIC(18,4)

    -- Get YearMth
	SELECT @sYearMth = MAX(msp.wYear + msp.wMonth)
	FROM Rollsmary.dbo.mSettlePeriod msp
	WHERE GETDATE() BETWEEN msp.wStartDateTime AND msp.wEndDateTime

	IF @sYearMth IS NULL
	BEGIN
		SET @sYearMth = CONVERT(VARCHAR(4), YEAR(@sCutOffDate)) + RIGHT('0' + CAST(MONTH(@sCutOffDate) AS VARCHAR(2)), 2);
	END


	-------------------------------------------------------------------------
	INSERT INTO #tmpCurrRate        
	SELECT * 
    FROM Rollsmary.[dbo].[fnGetCurrList_All] ('', 'HKD', NULL, '')

	INSERT INTO #sSettleCurrList
	(   
	    wYearMth ,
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
	(	
		wTableType ,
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

	SET @sAgentCodeIn = @pAgentCodeIn;

	SELECT  @sAgentCode =  ma.wAgentCode, 
	        @sType = ma.wType 
	FROM Rollsmary.dbo.mAgent ma WITH (NOLOCK) 
	WHERE ma.wAgentCodeIn = @pAgentCodeIn

	IF (@sType != 'AGENT') BEGIN
		SELECT @sAgentCodeIn = wAgentCodeIn 
		FROM  Rollsmary.dbo.mAgent ma WITH (NOLOCK) 
		WHERE ma.wAgentCode = @sAgentCode 
		      AND ma.wType = 'AGENT' AND ma.wStatus = 'A'
	 END

	-------------------------------------------------------------------------

    -- Get Agent Level
	SELECT @sCurLevel = wAgentLevel 
	FROM Rollsmary.dbo.mAgent with (nolock) 
	WHERE wAgentCodeIn = @sAgentCodeIn	

	--下線資料
	SELECT *
	INTO #sSubAgentCodeIn
	FROM Rollsmary.dbo.mAgentLevel mal
	WHERE mal.wLvlAgentCodeIn = @sAgentCodeIn AND
		  (
			mal.wEffectYearMth <= @sYearMth AND
            (mal.wExpireYearMth ='' OR mal.wExpireYearMth >= @sYearMth)
		  )

	INSERT INTO #sAgentLevelInfo (wLevel, wAgentCodeIn, wAgentLevel, wAgentCodeIn_Up, wAgentLevel_Up, wDirectDownLine, wTotalDownLine)
	SELECT ( m.wAgentLevel- @sCurLevel),
			  m.wAgentCodeIn, 
			  m.wAgentLevel,			
			  m.wUpLvlAgentCodeIn AS  wAgentCodeIn_Up, 
			  m.wAgentLevel - 1,
			  0, 
			  0
		FROM Rollsmary.dbo.mAgent m WITH  (nolock)
		INNER JOIN #sSubAgentCodeIn sba ON  sba.wAgentCodeIn = m.wAgentCodeIn
		WHERE(m.wAgentLevel >= 3 AND m.wStatus IN ('A','I'))
		ORDER BY m.wAgentLevel

	;WITH cteTotalDirectLine AS 
	(
	   SELECT wAgentCodeIn_Up,
	          COUNT(*) AS wDirectDownLine
	   FROM   #sAgentLevelInfo s
	   GROUP BY wAgentCodeIn_Up
	)
	UPDATE s 
	SET s.wDirectDownLine = d.wDirectDownLine 
	FROM #sAgentLevelInfo s
	INNER JOIN cteTotalDirectLine d ON d.wAgentCodeIn_Up=s.wAgentCodeIn

	;WITH cteTotalDownLine AS 
	( 
		SELECT lv.wLvlAgentCodeIn, 
		       COUNT(*) AS wTotalDownLine
		FROM  Rollsmary.dbo.mAgentLevel lv with (nolock)
		INNER JOIN #sAgentLevelInfo s on s.wAgentCodeIn = lv.wLvlAgentCodeIn
		WHERE lv.wAgentCodeIn!=lv.wLvlAgentCodeIn
		      AND (wEffectYearMth <= @sYearMth AND (wExpireYearMth = '' OR wExpireYearMth > = @sYearMth))
			  AND lv.wAgentCodeIn IN ( SELECT wAgentCodeIn FROM #sAgentLevelInfo )
		GROUP BY lv.wLvlAgentCodeIn
	)
	UPDATE s 
	SET s.wTotalDownLine = tt.wTotalDownLine
	FROM #sAgentLevelInfo s
	INNER JOIN cteTotalDownLine tt ON tt.wLvlAgentCodeIn = s.wAgentCodeIn

	-------------------------------------------------------------------------

	--下線貸款
	--總貸款
	INSERT INTO #sIOU
	EXEC [Rollsmary].[spq].[GetAgentSummaryCredit_UpLvl_V3] @sAgentCodeIn,'N','A','HKD' 

	SELECT TOP 1 @sIOUAmtHKD = (wTTLOutstanding_CAP + wTTLOutstanding_MTH + wTTLOutstanding_MASTER + 
								wTTLOutstanding_CREDIT + wTTLOutstanding_IOU + wTTLOutstanding_CIO + 
								wTTLOutstanding_CH + wTTLOutstanding_Y + wTTLOutstanding_F + wTTLOutstanding_POKER) -
								(wOutstanding_CAP + wOutstanding_MTH + wOutstanding_MASTER + 
								wOutstanding_CREDIT + wOutstanding_IOU + wOutstanding_CIO + 
								wOutstanding_CH + wOutstanding_Y + wOutstanding_F + wOutstanding_POKER)
	FROM #sIOU

	SET @sIOUAmtHKD = ISNULL(@sIOUAmtHKD,0)

	--下線轉碼
	;WITH cteAgentBalRollingMonth AS(
		SELECT ssa.wLvlAgentCodeIn AS wAgentCodeIn,
		       SUM(mabrm.wRollingAPlayHKD) AS wRollingAPlayHKD, 
			   SUM(mabrm.wRollingBPlayHKD) AS wRollingBPlayHKD
		FROM Rollsmary.dbo.mAgentBalRollingMonth mabrm
		INNER JOIN #sSubAgentCodeIn ssa ON ssa.wAgentCodeIn = mabrm.wAgentCodeIn
		WHERE ssa.wAgentCodeIn <> @sAgentCodeIn
		GROUP BY ssa.wLvlAgentCodeIn
	)
	INSERT INTO #sRoll
	(
	    wAgentCodeIn,
	    wRollingAPlayHKD,
	    wRollingBPlayHKD
	)
	SELECT cabrm.wAgentCodeIn,
		   cabrm.wRollingAPlayHKD,
		   cabrm.wRollingBPlayHKD
	FROM cteAgentBalRollingMonth  cabrm

	--下線收益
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

	INSERT INTO #sComm (wAgentCodeIn , wCommAmtHKD, wDrinkShareAmtHKD, wDrinkNonShareAmtHKD)	
	SELECT 
	    sba.wLvlAgentCodeIn AS wAgentCodeIn,
	    SUM(ISNULL(lc.wComm,0) * (ISNULL(crl.wFxRateDaily, 1) / ISNULL(crl.wFxRateDivideDaily, 1))) AS wCommAmtHKD,
		SUM(ISNULL(lc.wDrinkShare,0) * (ISNULL(crl.wFxRateDaily, 1) / ISNULL(crl.wFxRateDivideDaily, 1))) AS wDrinkShareAmtHKD,
		SUM(ISNULL(lc.wDrinkNonShare,0) * (ISNULL(crl.wFxRateDaily, 1) / ISNULL(crl.wFxRateDivideDaily, 1))) AS wDrinkNonShareAmtHKD

	FROM #sSubAgentCodeIn  sba 
	INNER JOIN #sLocalCommRtnList lc ON sba.wAgentCodeIn = lc.wAgentCodeIn 
	LEFT JOIN #sTmpCurrList crl ON crl.wCurr = lc.wOrgCurrCode
	WHERE sba.wAgentCodeIn <> @sAgentCodeIn
	GROUP BY sba.wLvlAgentCodeIn

	INSERT INTO #sRtnDataFinanceApps_GetSubAgentSummary (
		AgentCodeIn ,
	    SubDirectDownCount  ,          -- 直屬下線人數
	    SubTotalCount ,			       -- 合共下線人數
	    IouAmountHKD ,                -- 下線貸款(折算HKD)
		RollingAPlayHKD,             -- 下線轉碼A數(折算HKD)
		RollingBPlayHKD,            -- 下線轉碼B數(折算HKD)
		CommHKD,                       -- 下線收益(折算HKD)
		DrinkShareAmtHKD,
		DrinkNonShareAmtHKD
	)
	SELECT 
		ma.wAgentCodeIn,
		ISNULL(li.wDirectDownLine,0),
		ISNULL(li.wTotalDownLine,0),
		ISNULL(@sIOUAmtHKD,0),
		ISNULL(sr.wRollingAPlayHKD,0),
		ISNULL(sr.wRollingBPlayHKD,0),
		ISNULL(c.wCommAmtHKD,0),
		ISNULL(c.wDrinkShareAmtHKD,0),
		ISNULL(c.wDrinkNonShareAmtHKD,0)  
	FROM Rollsmary.dbo.mAgent ma
	LEFT JOIN #sAgentLevelInfo li ON li.wAgentCodeIn = ma.wAgentCodeIn
	LEFT JOIN #sRoll sr ON sr.wAgentCodeIn = ma.wAgentCodeIn
	LEFT JOIN #sComm c ON c.wAgentCodeIn = ma.wAgentCodeIn
	WHERE ma.wAgentCodeIn = @sAgentCodeIn

    SELECT * FROM #sRtnDataFinanceApps_GetSubAgentSummary

	IF OBJECT_ID('tempdb..#sRtnDataFinanceApps_GetSubAgentSummary') IS NOT NULL
		DROP TABLE #sRtnDataFinanceApps_GetSubAgentSummary
	IF OBJECT_ID('tempdb..#sAgentLevelInfo') IS NOT NULL
		DROP TABLE #sAgentLevelInfo
	IF OBJECT_ID('tempdb..#tmpCurrRate') IS NOT NULL
		DROP TABLE #tmpCurrRate
	IF OBJECT_ID('tempdb..#sTmpCurrList') IS NOT NULL
		DROP TABLE #sTmpCurrList
	IF OBJECT_ID('tempdb..#sSettleCurrList') IS NOT NULL
		DROP TABLE #sSettleCurrList
	IF OBJECT_ID('tempdb..#sSubAgentCodeIn') IS NOT NULL
		DROP TABLE #sSubAgentCodeIn
	IF OBJECT_ID('tempdb..#sIOU') IS NOT NULL
		DROP TABLE #sIOU
	IF OBJECT_ID('tempdb..#sRoll') IS NOT NULL
		DROP TABLE #sRoll
	IF OBJECT_ID('tempdb..#sComm') IS NOT NULL
		DROP TABLE #sComm
	IF OBJECT_ID('tempdb..#sLocalCommRtnList') IS NOT NULL
		DROP TABLE #sLocalCommRtnList

END

GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [apiGet].[Finance_GetAgentSummaryTotInHKD]
(
    @pAgentCodeIn VARCHAR(14)
	/*
		Finance App
		2.4 Get Agent Summary Total in HKD 戶口概況(概覽)


		EXEC [apiGet].[Finance_GetAgentSummaryTotInHKD] '10000000015857'
	*/
)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	DECLARE  @sRtnLst AS TABLE
	  ( 
		TotalIOUHKD            NUMERIC(18, 4)  NOT NULL,--總貸款
		TotalCapitalHKD        NUMERIC(18, 4)  NOT NULL,--總股本
		TotalStoreCashChipHKD  NUMERIC(18, 4)  NOT NULL,--總存款
		TotalRollingHKDCurMth  NUMERIC(18, 4)  NOT NULL,--總轉碼(本月)
		TotalRollingHKDLastMth NUMERIC(18, 4)  NOT NULL,--總轉碼(上月)
		TotalWinLossHKDCurMth  NUMERIC(18, 4)  NOT NULL,--總上下數(本月)
		TotalWinLossHKDLastMth NUMERIC(18, 4)  NOT NULL ,--總上下數(上月)
		TotalExpenseHKDCurMth  NUMERIC(18, 4)  NOT NULL --總消費(本月)
	);

	--FOR DBML 
	 
	  --Select * from @sRtnLst
	  --RETURN
	


	DECLARE @sTotalIOUHKD            NUMERIC(18, 4) = 0,--總貸款
		    @sTotalCapitalHKD        NUMERIC(18, 4) = 0,--總股本
		    @sTotalStoreCashChipHKD  NUMERIC(18, 4) = 0,--總存款
		    @sTotalRollingHKDCurMth  NUMERIC(18, 4) = 0,--總轉碼(本月)
		    @sTotalRollingHKDLastMth NUMERIC(18, 4) = 0,--總轉碼(上月)
		    @sTotalWinLossHKDCurMth  NUMERIC(18, 4) = 0,--總上下數(本月)
		    @sTotalWinLossHKDLastMth NUMERIC(18, 4) = 0, --總上下數(上月)
			@sTotalExpenseHKDCurMth NUMERIC(18, 4) = 0, --總消費(本月)

		    @sCommHKD NUMERIC(18,4) = 0 --個人佣金(折算HKD)


	--總貸款
	CREATE table #sIOU (	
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

	--匯率
	CREATE TABLE #tmpCurrRate
	(
		wCurrCode VARCHAR(3),
		wCName NVARCHAR(30),
		wEName VARCHAR(30),
		wFxRate DECIMAL(18,6),
		wFxRateDivide DECIMAL(18,6),
		wFxRate_Mth DECIMAL(18,6),
		wFxRateDivide_Mth DECIMAL(18,6),
		wToCurrCode VARCHAR(3),
		wCurrCodeAvailable CHAR(1)
	)	

	--日期
	CREATE TABLE #sYearMthList (
		wYearMth VARCHAR(6),
		wMthCount INT 
	);
	----------CREATE TABLE END --------------
	DECLARE @sAgentCodeIn varchar(14),
	        @sLoopMth INT =1,
			@sYearMth VARCHAR(6),
			@sCutOffDate DATETIME = CONVERT(DATE, GETDATE());

	SET @sAgentCodeIn = @pAgentCodeIn;

	-- Get YearMth
	SELECT @sYearMth = MAX(msp.wYear + msp.wMonth)
	FROM Rollsmary.dbo.mSettlePeriod msp
	WHERE GETDATE() BETWEEN msp.wStartDateTime AND msp.wEndDateTime

	IF @sYearMth IS NULL
	BEGIN
		SET @sYearMth = CONVERT(VARCHAR(4), YEAR(@sCutOffDate)) + RIGHT('0' + CAST(MONTH(@sCutOffDate) AS VARCHAR(2)), 2);
	END


	DECLARE @sAgentCode NVARCHAR(20) ,
			@sType VARCHAR(10);

	SELECT  @sAgentCode =  ma.wAgentCode,@sType = ma.wType FROM Rollsmary.dbo.mAgent ma WITH (NOLOCK) WHERE ma.wAgentCodeIn = @pAgentCodeIn
	IF (@sType != 'AGENT') 
	BEGIN
		SELECT @sAgentCodeIn = wAgentCodeIn 
		FROM Rollsmary.dbo.mAgent ma WITH (NOLOCK)  
		WHERE ma.wAgentCode = @sAgentCode 
			AND ma.wType = 'AGENT' AND ma.wStatus = 'A'
	END

	---------------------------------------------------------------------------------------------------------------------

	--匯率
	INSERT INTO #tmpCurrRate        
	SELECT * FROM Rollsmary.[dbo].[fnGetCurrList_All]('HKD', '', NULL, '')

	---------------------------------------------------------------------------------------------------------------------

	-- 參考sp:[spq].[GetAgentPointExp_V2]，積分,佣金,消費的匯率要跟查數易那邊積分概況的平均匯率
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

	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArchAgentCommDrinkDtl VARCHAR(1)

	SET @sTable = 'eAgentCommDrinkDtl';
	SET @sDateTime = @sYearMth + '01';
	EXEC Rollsmary.spq.GetUseArch @pTable = @sTable,   -- varchar(50)
							      @pDateTime = @sDateTime,	 -- varchar(20)
							      @pUseArch = @sUseArchAgentCommDrinkDtl OUTPUT;	--varchar(1)

	--參考sp:Rollsmary.spq.GetAgentPointAndCommByYearMth
	;WITH cteAllAgentCommDrinkDtl AS (
	   SELECT eacdd.wCommSettleCurrCode,
			  eacdd.wCommOrg
	   FROM Rollsmary.dbo.eAgentCommDrinkDtl AS eacdd
	   WHERE eacdd.wYearMth = @sYearMth AND
	         eacdd.wAgentCodeIn = @sAgentCodeIn

	   UNION ALL

	   SELECT vacdd.wCommSettleCurrCode,
		      vacdd.wCommOrg
	   FROM Rollsmary.arch.vwAgentCommDrinkDtl AS vacdd
	   WHERE @sUseArchAgentCommDrinkDtl = 'Y' AND
	   		 vacdd.wYearMth = @sYearMth AND
			 vacdd.wAgentCodeIn = @sAgentCodeIn
	)
	--個人佣金(折算HKD), 暫時只需要取本月的
	SELECT @sCommHKD = SUM(caacdd.wCommOrg * (ISNULL(stcl.wFxRateDaily, 1) / ISNULL(stcl.wFxRateDivideDaily, 1)))
	FROM cteAllAgentCommDrinkDtl caacdd
	LEFT JOIN #sTmpCurrList stcl ON stcl.wCurr = caacdd.wCommSettleCurrCode AND stcl.wToCurr = 'HKD' 

	-------------------------------------------------------------------------------
			    
	--總貸款	
	INSERT INTO #sIOU
	EXEC Rollsmary.[spq].[GetAgentSummaryCredit_UpLvl_V3] @sAgentCodeIn,'N','A','HKD' 

	SELECT @sTotalIOUHKD = ISNULL((i.wRealOutstanding_CAP + i.wRealOutstanding_MTH + i.wRealOutstanding_MASTER + i.wRealOutstanding_CREDIT + 
								   i.wRealOutstanding_IOU + i.wRealOutstanding_CIO + i.wRealOutstanding_CH + i.wRealOutstanding_F + i.wRealOutstanding_Y +i.wRealOutstanding_POKER),0) 
	FROM #sIOU i

	-------------------------------------------------------------------------------
			
	SELECT @sTotalCapitalHKD = SUM((ISNULL(ab.wCapitalAmt, 0) + ISNULL(ab.wForeignCapitalAmt, 0)) * (1/ISNULL(curr.wFxRate,1))), --股本
		   @sTotalStoreCashChipHKD = ISNULL(SUM((ISNULL(ab.wStoreCashChip, 0) + ISNULL(ab.wMthInterestAmt, 0) + ISNULL(ab.wStoreChip, 0)
									+ ISNULL(ab.wCapitalAmt, 0) + ISNULL(ab.wForeignCapitalAmt, 0)) * (1/ISNULL(curr.wFxRate,1))),0) 
									+ ISNULL(@sCommHKD,0) --總存款 = 卡錢 + 股本 + 月息 + 存單 + 個人佣金
	FROM Rollsmary.dbo.mAgentBal ab
	Inner JOIN #tmpCurrRate curr ON ab.wCurrCode = curr.wToCurrCode
	WHERE ab.wAgentCodeIn = @sAgentCodeIn

	-------------------------------------------------------------------------------

	--本月和上月的月份
	WHILE @sLoopMth >= 0 BEGIN
	INSERT INTO #sYearMthList (wYearMth, wMthCount)
	   SELECT
		CONVERT(VARCHAR(6), CAST(DATEADD(MONTH, @sLoopMth * -1, @sYearMth + '01') AS DATETIME2), 112), 
		@sLoopMth

        SET @sLoopMth = @sLoopMth -1
	END
   
    --下線戶口 
	SELECT v.wAgentCodeIn, v.wLvlAgentCodeIn
	INTO #sSubAgentCodeInRolling
	FROM Rollsmary.dbo.mAgentLevel v
	INNER JOIN Rollsmary.dbo.mAgent a ON a.wAgentCodeIn=v.wAgentCodeIn
	WHERE v.wLvlAgentCodeIn = @sAgentCodeIn
	      AND v.wEffectYearMth <= @sYearMth 
	      AND (v.wExpireYearMth = '' OR v.wExpireYearMth >= @sYearMth)

	--SELECT @sTotalRollingHKDCurMth = SUM(IIF(syl.wMthCount = 0,ISNULL(mabrm.wRollingAPlayHKD_WithoutInstant,0) + ISNULL(mabrm.wRollingBPlayHKD_WithoutInstant,0),0)) ,--本月轉碼(不包括即出)
	--	   @sTotalRollingHKDLastMth = SUM(IIF(syl.wMthCount = 1,ISNULL(mabrm.wRollingAPlayHKD_WithoutInstant,0) + ISNULL(mabrm.wRollingBPlayHKD_WithoutInstant,0),0)),--上月轉碼(不包括即出)

	SELECT @sTotalRollingHKDCurMth = SUM(IIF(syl.wMthCount = 0,ISNULL(mabrm.wRollingAPlayHKD,0) + ISNULL(mabrm.wRollingBPlayHKD,0),0)) ,--本月轉碼(不包括即出)
		   @sTotalRollingHKDLastMth = SUM(IIF(syl.wMthCount = 1,ISNULL(mabrm.wRollingAPlayHKD,0) + ISNULL(mabrm.wRollingBPlayHKD,0),0)),--上月轉碼(不包括即出)
		   @sTotalWinLossHKDCurMth = SUM(IIF(syl.wMthCount = 0,ISNULL(mabrm.wWinLossAPlayHKD,0) + ISNULL(mabrm.wWinLossBPlayHKD,0),0)),--本月上下數(不包括即出)
		   @sTotalWinLossHKDLastMth = SUM(IIF(syl.wMthCount = 1,ISNULL(mabrm.wWinLossAPlayHKD,0) + ISNULL(mabrm.wWinLossBPlayHKD,0),0))--上月月上下數(不包括即出)
	FROM Rollsmary.dbo.mAgentBalRollingMonth mabrm	 	
	INNER JOIN #sYearMthList syl ON syl.wYearMth = mabrm.wYearMth
	INNER JOIN #sSubAgentCodeInRolling sba ON sba.wAgentCodeIn = mabrm.wAgentCodeIn 

	-------------------------------------------------------------------------------
	--消費
	
		SET @sTotalExpenseHKDCurMth = (SELECT 
			SUM(ISNULL(e.wAmount, 0) * (1/curr.wFxRate))				 		
		FROM 
			RollsMary.dbo.eExpTran e with (nolock) 
		INNER JOIN 
			RollsMary.dbo.mSettlePeriod m with (nolock) on m.wPeriodCodeIn=e.wPeriodCodeIn
		INNER JOIN
			#tmpCurrRate curr with (nolock) on e.wCurCode = curr.wToCurrCode
		WHERE 
			wAgentCodeIn = @sAgentCodeIn
			and m.wYear+m.wMonth=@sYearMth)
		
	-------------------------------------------------------------------------------



	INSERT INTO @sRtnLst
	 (
		TotalIOUHKD,
		TotalCapitalHKD,
		TotalStoreCashChipHKD,
		TotalRollingHKDCurMth,
		TotalRollingHKDLastMth,
		TotalWinLossHKDCurMth,
		TotalWinLossHKDLastMth,
		TotalExpenseHKDCurMth
	) 
	SELECT ISNULL(@sTotalIOUHKD,0),
	       ISNULL(@sTotalCapitalHKD,0),
	       ISNULL(@sTotalStoreCashChipHKD,0),
	       ISNULL(@sTotalRollingHKDCurMth,0),
	       ISNULL(@sTotalRollingHKDLastMth,0),
	       ISNULL(@sTotalWinLossHKDCurMth,0),
	       ISNULL(@sTotalWinLossHKDLastMth,0),
		   ISNULL(@sTotalExpenseHKDCurMth,0)

	SELECT * FROM @sRtnLst

	IF OBJECT_ID('tempdb..#sIOU') IS NOT NULL
		DROP TABLE #sIOU
	IF OBJECT_ID('tempdb..#sSettleCurrList') IS NOT NULL
		DROP TABLE #sSettleCurrList
	IF OBJECT_ID('tempdb..#sTmpCurrList') IS NOT NULL
		DROP TABLE #sTmpCurrList
	IF OBJECT_ID('tempdb..#tmpCurrRate') IS NOT NULL
		DROP TABLE #tmpCurrRate
	IF OBJECT_ID('tempdb..#sSubAgentCodeInRolling') IS NOT NULL
		DROP TABLE #sSubAgentCodeInRolling;
	IF OBJECT_ID('tempdb..#sYearMthList') IS NOT NULL
		DROP TABLE #sYearMthList;


END






GO

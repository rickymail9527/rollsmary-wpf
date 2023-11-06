-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [spq].[GetRptCreditControlV2] (
		/* 
			版面: 信用監控列表 

			EXEC spq.GetRptCreditControlV2 '','N','','N','N','N',-1,-1,-1,-1,-1,-1,0,0,0,0,0,0,0,0,0,0,0,NULL,NULL,NULL,NULL,NULL,NULL,'N','N','N','N','N','','1900-01-01'		
		*/

		--@pType					VARCHAR(10) = 'ALL',		-- ALL/NEW/FOLLOW/BLACKLIST/BOOKMARK
		@pAgentCodeIn				VARCHAR(14) = '',
		@pShowSubsidiary			CHAR(1) = 'Y',				-- N = 單一 / Y = 包括下線 (顯示下線名) / D = 直接信貸 (單一 但數字包括下線)		
		--@pTeam						VARCHAR(1) = '',
		@pLabel						VARCHAR(1000) = '',
	
		@pOnlyOverdue				CHAR(1) = 'N',				-- 只計算過期單 (顥示必為全部單...只用作 Filter 無還款天數時用)
																-- 對應欄位 wOverdueDayPassed | wOverdueHKD
		@pIsBookmark				CHAR(1) = 'N',				-- 關注戶口
		@pNotShowHoldComm			CHAR(1) = 'N',				-- 不顯示HOLD 佣
		@pFailFm					INT	= -1,					-- 不逹標次數	Fm 
		@pFailTo					INT	= -1,					-- 不逹標次數	To
		@pDisConnectFm				INT	= -1,					-- 失聯次數		Fm 
		@pDisConnectTo				INT	= -1,					-- 失聯次數		To
		@pAppointmentFm				INT	= -1,					-- 約見次數		Fm (只計算已過去之日期)
		@pAppointmentTo				INT	= -1,					-- 約見次數		To
		@pDayPassedFm				INT = 0,					-- 過期天數		FM
		@pDayPassedTo				INT	= 0,					-- 過期天數		To
		@pNoReturnFm				INT = 0,					-- 無還款天數	FM
		@pNoReturnTo				INT	= 0,					-- 無還款天數	To
		@pOutStandingPenaltyFm		INT	= 0,					-- 倘欠利息		FM
		@pOutStandingPenaltyTo		INT	= 0,					-- 倘欠利息		To
		@pOverdueFm					NUMERIC(18,4) = 0,			-- 過期數		FM
		@pOverdueTo					NUMERIC(18,4) = 0,			-- 過期數		To
		@pOverdueOrderPc			NUMERIC(18,4) = 0,			-- 過期單比例
		@pOverdueAmtPc				NUMERIC(18,4) = 0,			-- 過期數比例
		@pCreditExpDay				INT = 0,					-- 批額過期日數	(預算幾多天內批額會過期)
		@pAppointmentDateFm			DATE = NULL,				-- 約見日期		Fm
		@pAppointmentDateTo			DATE = NULL,				-- 約見日期		To
		@pFollowDateFm				DATE = NULL,				-- 跟進日期		Fm
		@pFollowDateTo				DATE = NULL,				-- 跟進日期		To
		@pSolutionExpDateFm			DATE = NULL,				-- 方案到期日	Fm
		@pSolutionExpDateTo			DATE = NULL,				-- 方案到期日	To
		@pBadDebtOnly				CHAR(1) = 'N',				-- 只顯示壞帳
		@pFreezeOnly				CHAR(1) = 'N',				-- 只顯示凍結
		@pShowALL					CHAR(1) = 'N',				-- 顯示所有
		@pHasPlan					CHAR(1) = 'N',				-- 有方案 
		@pNoPlan					CHAR(1) = 'N',				-- 冇方案
		@pAppointmentStatus			VARCHAR(10) = '',			-- 約見狀態
		@pDate						DATETIME = NULL,

		@pContactMethordType		VARCHAR(10) = '',			-- 聯絡方式
		@pResponseStatus			VARCHAR(15) = '',			-- 接聽狀態
		@pHaveStoreNoInt			CHAR(1) = 'N',				-- 停息
		@pNonNotice					CHAR(1) = 'N',				-- 未通報戶口
		@pSmallAmount				CHAR(1)	= 'N',				-- 小額
		@pAttention					CHAR(1) = 'N',				-- 專案
		@pCreditFull				CHAR(1) = 'N',				-- 額度屆滿
		@pFirstCreditMarkerExpire	CHAR(1) = 'N',				-- 首次批額簽碼過期
		@pInterestOnly				CHAR(1) = 'N',				-- 只有利息戶口顯示
		@pGroup						CHAR(1) = 'N',				-- 群組
		@pHoldComm					CHAR(1) = 'N',				-- HOLD佣出M
		@pWithoutFreezeAmt			CHAR(1) = 'N',				-- 扣除凍結數
		@pDayMissingContactFm		INT = 0,					-- 失聯天數 Fm
		@pDayMissingContactTo		INT = 0,					-- 失聯天數 To
		@pSuccessFm					INT	= -1,					-- 約見逹標次數	Fm 
		@pSuccessTo					INT	= -1,					-- 約見逹標次數	To
		@pLineGrp					NVARCHAR(10) = ''           -- 線組 --2017-05-05 加上wLineGrp處理

)AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	/*
	DECLARE @RtnTable TABLE(
			wAgentSort								BIGINT,
			wSort1									NVARCHAR(20),
			wUpAgentLstOverDueDay					INT,	
			wAgentCodeIn							varchar(18),
			wAmountHKD								numeric(18,4),
			wStdOutstandingExpire					NUMERIC(18, 4),
			wStdNonOutstandingExpire				NUMERIC(18, 4),
			wOperationOutstandingExpire				NUMERIC(18, 4),
			wOperationNonOutstandingExpire			NUMERIC(18, 4),
			wForeignnOutstandingExpire				NUMERIC(18, 4),
			wForeignNonOutstandingExpire			NUMERIC(18, 4),
			wForeignDetailOutstandingExpire			NUMERIC(18, 4),
			wForeignDetailOutstandingNonExpire		NUMERIC(18, 4),
			wTotCreditAmt							NUMERIC(18, 4),
			wIsFreezedAmtHKD						NUMERIC(18,4),
			wFreezeStoreAmtHKD						NUMERIC(18,4),
			wFreezeStoreAmtLineHKD					NUMERIC(18, 4),
			wPenalty								NUMERIC(18, 4),
			wPenaltyHKD								numeric(18,4),
			wAgentCode								NVARCHAR(20),
			wAgentCName								NVARCHAR(30),
			wAgentCode_Display						NVARCHAR(40),
			wUpAgentCodeIn							varchar(18),
			wUpAgentCode							NVARCHAR(20),
			wUpAgentCName							NVARCHAR(30),
			wUpAgentCode_Display					NVARCHAR(40),
			wGrpAgentCodeIn							varchar(18),
			wGrpAgentCode							NVARCHAR(20),
			wGrpAgentCName							NVARCHAR(30),
			wGrpAgentCode_Display					NVARCHAR(40),
			wCreateDate								DATETIME,
			wResponse								NVARCHAR(1000),
			wRemark									NVARCHAR(1000),
			wPaymentMethod							NVARCHAR(1000),
			wPaymentRemark							NVARCHAR(1000),
			wRemind									NVARCHAR(1000),
			wStatus									NVARCHAR(20),
			wDelayCount								INT,
			wLstIOUDateTime							DATETIME,
			wLstOverDueDay							INT,
			wFollowDate								DATETIME,
			wSite									NVARCHAR(50),
			wIsBookmark								varchar(1),
			wIsAttention							VARCHAR(1),
			wIsGroup								VARCHAR(1),
			wAppointmentCount						int,
			wFailCount								int,
			wDisConnectCount						int,
			wDayPassed								int,
			wLastSettleDay							int,
			wOverdueHKD								numeric(18,4),
			wFirstAppointmentDt						datetime2(7),
			wFirstFollowDt							datetime2(7),
			wFirstSolutionExpDt						date,
			wHoldCommCount							int,
			wOverdueOrderPc							numeric(12,6),
			wOverdueAmtPc							numeric(12,6),
			wCreditExpDay							int,
			wAppointmentStatus						varchar(10),
			wHasPlan								CHAR(1),
			wAssessRemark							nvarchar(4000),
			wPenaltyProblemRemark					nvarchar(2000),
			wTmpCreditRemark						nvarchar(2000)
	)
	SELECT * FROM @RtnTable
		RETURN
	--*/	
	DECLARE @sCheckPlan CHAR(1) = 'A';
	
	IF (@pHasPlan = @pNoPlan)
		SET @sCheckPlan = 'A'
	ELSE IF @pHasPlan = 'Y'
		SET @sCheckPlan = 'Y'
	ELSE IF @pNoPlan = 'Y'
		SET @sCheckPlan = 'N'

	CREATE TABLE #RtnTable (
		wAgentSort								BIGINT,
		wSort1									NVARCHAR(20),
		wUpAgentLstOverDueDay					INT,	
		wAgentCodeIn							varchar(18),
		wAmountHKD								NUMERIC(18,4),
		wStdOutstandingExpire					NUMERIC(18, 4),
		wStdNonOutstandingExpire				NUMERIC(18, 4),
		wOperationOutstandingExpire				NUMERIC(18, 4),
		wOperationNonOutstandingExpire			NUMERIC(18, 4),
		wForeignnOutstandingExpire				NUMERIC(18, 4),
		wForeignNonOutstandingExpire			NUMERIC(18, 4),
		wForeignDetailOutstandingExpire			NUMERIC(18, 4),
		wForeignDetailOutstandingNonExpire		NUMERIC(18, 4),
		wTotCreditAmt							NUMERIC(18, 4),
		--wFreezeAmt								NUMERIC(18, 4),
		wIsFreezedAmtHKD						NUMERIC(18,4),
		wFreezeStoreAmtHKD						NUMERIC(18,4),
        wFreezeStoreAmtLineHKD					NUMERIC(18, 4),
		wPenalty								NUMERIC(18, 4),
		wPenaltyHKD								NUMERIC(18,4),
		wAgentCode								NVARCHAR(20),
		wAgentCName								NVARCHAR(30),
		wAgentCode_Display						NVARCHAR(40),
		wUpAgentCodeIn							varchar(18),
		wUpAgentCode							NVARCHAR(20),
		wUpAgentCName							NVARCHAR(30),
		wUpAgentCode_Display					NVARCHAR(40),
		wGrpAgentCodeIn							varchar(18),
		wGrpAgentCode							NVARCHAR(20),
		wGrpAgentCName							NVARCHAR(30),
		wGrpAgentCode_Display					NVARCHAR(40),
		wCreateDate								DATETIME,
		wResponse								NVARCHAR(1000),
		wRemark									NVARCHAR(1000),
		wPaymentMethod							NVARCHAR(1000),
		wPaymentRemark							NVARCHAR(1000),
		wRemind									NVARCHAR(1000),
		wStatus									NVARCHAR(20),
		wDelayCount								INT,
		wLstIOUDateTime							DATETIME,
		wLstOverDueDay							INT,
		wFollowDate								DATETIME,
		wSite									NVARCHAR(50),
		wIsBookmark								varchar(1),
		wIsAttention							VARCHAR(1),
		wIsGroup								VARCHAR(1),
		wAppointmentCount						int,
		wFailCount								int,
		wDisConnectCount						int,
		wDayPassed								int,
		wLastSettleDay							int,
		wOverdueHKD								numeric(18,4),
		wFirstAppointmentDt						datetime2(7),
		wFirstFollowDt							datetime2(7),
		wFirstSolutionExpDt						date,
		wHoldCommCount							int,
		wOverdueOrderPc							numeric(12,6),
		wOverdueAmtPc							numeric(12,6),
		wCreditExpDay							int,
		wAppointmentStatus						varchar(10),
		wHasPlan								CHAR(1),
		wAssessRemark							nvarchar(4000),
		wPenaltyProblemRemark					nvarchar(2000),
		wTmpCreditRemark						nvarchar(2000)
	)

	CREATE TABLE  #sTmpLstMarkerAgent(		
		wAgentCodeIn varchar(14)
		,wCurrDateTime datetime2(7)
		,wType CHAR(1)
	)
	CREATE CLUSTERED INDEX idx_sTmpLstMarkerAgent ON #sTmpLstMarkerAgent(wAgentCodeIn,wCurrDateTime)


	CREATE TABLE  #sTmpLstFirstCreditMarkerExpireAgent(		
		wAgentCodeIn varchar(14)		
	)
	CREATE CLUSTERED INDEX idx_sTmpLstFirstCreditMarkerExpireAgent ON #sTmpLstFirstCreditMarkerExpireAgent(wAgentCodeIn)
 
	DECLARE 
    	@sNow				DATETIME2,
	    @sSort1				int = 1,
		@sGrpAgentCodeIn	VARCHAR(14)
        
	SET @sNow = dbo.fnUTC8Now()
    --SET @sNow = ISNULL(@pDate,dbo.fnUTC8Now())
	SET @pAgentCodeIn = ISNULL(@pAgentCodeIn,'')
	SET @pLineGrp = ISNULL(@pLineGrp,'') --2017-05-05 加上wLineGrp處理
	SELECT wCurr AS wCurrCode, wToCurr AS wToCurrCode, wFxRate, 'D' AS wRateType INTO #sCurrRate FROM dbo.fnGetCurrListByDate('','HKD', dbo.fnUTC8Now())
    ----------------------------------------------------------------------------
    -- Exclude LineGrp
    ----------------------------------------------------------------------------
	DECLARE @sExcludeLineGrp AS TABLE (
    	wLineGrp			NVARCHAR(10) PRIMARY KEY
    )
    
    INSERT INTO @sExcludeLineGrp(wLineGrp)
	SELECT wLineGrp FROM mCompanyLineGrp clg WHERE wLineGrp != '' AND clg.wExpireYearMth = '' AND wHaveCounter = 1 GROUP BY wLineGrp
    ----------------------------------------------------------------------------
    -- For Agent Grouping & Agent Scope
    ----------------------------------------------------------------------------
	CREATE TABLE #sAgentGrouping (
    	wAgentCodeIn		VARCHAR(14) NOT NULL,
        wLvlAgentCodeIn		VARCHAR(14) NOT NULL,
		wGrpAgentCodeIn		VARCHAR(14),
		wAgentLevel			INT
        UNIQUE(wAgentCodeIn, wLvlAgentCodeIn, wGrpAgentCodeIn, wAgentLevel)
    )
    CREATE CLUSTERED INDEX idx_tmp_sAgentGrouping ON #sAgentGrouping(wAgentCodeIn)
    
    CREATE TABLE #sAgentFilter (
    	wAgentCodeIn		VARCHAR(14) PRIMARY KEY NOT NULL,
        wAgentLevel			INT
    )

	-- Temp use, for filter out 直接授信 & LineGrp
    INSERT INTO 
    	#sAgentFilter(wAgentCodeIn, wAgentLevel) 
    SELECT 
    	wAgentCodeIn, a.wAgentLevel
    FROM 
    	mAgent a
    LEFT JOIN
    	@sExcludeLineGrp filLineGrp ON a.wLineGrp = filLineGrp.wLineGrp
    WHERE 
    	(@pShowSubsidiary != 'D' OR ISNULL(wIsDirectCreditAcc, 'N') = 'Y')   -- WHEN 'D', only takes wIsDirectCreditAcc
    AND
    	filLineGrp.wLineGrp IS NULL
    
	--SELECT * FROM #sAgentFilter
	--SELECT @pAgentCodeIn
	-- 單一
    IF @pShowSubsidiary = 'N' BEGIN
		INSERT INTO
			#sAgentGrouping (wAgentCodeIn, wLvlAgentCodeIn)
		SELECT
			al.wAgentCodeIn, al.wAgentCodeIn
		FROM
			mAgentLevel al
		LEFT JOIN
			#sAgentFilter filDirectCredit ON al.wLvlAgentCodeIn = filDirectCredit.wAgentCodeIn
		WHERE
			al.wExpireYearMth = ''
		AND
			filDirectCredit.wAgentCodeIn IS NOT NULL
		AND 
			(@pAgentCodeIn = '' OR al.wAgentCodeIn = @pAgentCodeIn)
		GROUP BY
			al.wAgentCodeIn, al.wAgentCodeIn
		ORDER BY
			al.wAgentCodeIn

		--SELECT * FROM #sAgentGrouping

    END
    ELSE IF @pShowSubsidiary = 'Y' BEGIN 
		-- When 'Y', @pAgentCodeIn Exists => mAgentLevel, else => All Agent
		------包下線 = 自己連下線獨立顯示
    	IF @pAgentCodeIn = '' BEGIN
			INSERT INTO
				#sAgentGrouping (wAgentCodeIn, wLvlAgentCodeIn)
			SELECT
				a.wAgentCodeIn, a.wAgentCodeIn
			FROM
				mAgent a
			INNER JOIN
				#sAgentFilter fil ON a.wAgentCodeIn = fil.wAgentCodeIn
			WHERE
				ISNULL(a.wIsShareGrp, 'N') != 'Y' AND a.wAgentLevel > 2 AND wType = 'AGENT' AND a.wStatus = 'A'

		END
        ELSE BEGIN    					   
			INSERT INTO
				#sAgentGrouping (wAgentCodeIn, wLvlAgentCodeIn)
			SELECT
				al.wAgentCodeIn, al.wAgentCodeIn
			FROM
				mAgentLevel al
			INNER JOIN
				#sAgentFilter filDirectCredit ON al.wAgentCodeIn = filDirectCredit.wAgentCodeIn
			WHERE
				al.wExpireYearMth = '' 
			--AND ISNULL(al.wIsShareGrp, 'N') != 'Y'
			--AND al.wAgentLevel > 2
            AND
            	al.wLvlAgentCodeIn = @pAgentCodeIn
            GROUP BY
            	al.wAgentCodeIn
        END
    END  
	ELSE IF @pShowSubsidiary = 'D' BEGIN
		------直接授信 = 自己加非直接授信下線   
		IF @pAgentCodeIn = '' BEGIN

			WITH cteDirectAgent AS (
			SELECT
				wAgentCodeIn = a.wAgentCodeIn, a.wAgentLevel
			FROM
				mAgent a
			INNER JOIN
				#sAgentFilter fil ON a.wAgentCodeIn = fil.wAgentCodeIn 
			WHERE
				ISNULL(a.wIsShareGrp, 'N') != 'Y' AND a.wAgentLevel > 2 AND wType = 'AGENT' AND a.wStatus = 'A'
			), cteDirectCreditLevel AS (
				SELECT 
					al.wAgentCodeIn, wDirectCreditAgentLevel = MAX(dc.wAgentLevel)
				FROM 
					dbo.mAgentLevel al 
				INNER JOIN
					cteDirectAgent dc ON al.wLvlAgentCodeIn = dc.wAgentCodeIn
				WHERE
					al.wExpireYearMth = ''
				GROUP BY 
					al.wAgentCodeIn
			)

			INSERT INTO
				#sAgentGrouping (wAgentCodeIn, wLvlAgentCodeIn)
			SELECT
				dcal.wAgentCodeIn, wLvlDirectCreditAgentCodeIn = al.wLvlAgentCodeIn
			FROM
				cteDirectCreditLevel dcal
			INNER JOIN
				dbo.mAgentLevel al ON al.wAgentCodeIn = dcal.wAgentCodeIn AND al.wAgentLevel = dcal.wDirectCreditAgentLevel
			WHERE
				al.wExpireYearMth = ''
            GROUP BY
            	dcal.wAgentCodeIn, al.wLvlAgentCodeIn
		END
        ELSE BEGIN  
       
			;WITH cteDirectAgent AS (
			SELECT
				wAgentCodeIn = al.wAgentCodeIn, wAgentLevel = MAX(filDirectCredit.wAgentLevel)
			FROM
				mAgentLevel al
			INNER JOIN
				#sAgentFilter filDirectCredit ON al.wAgentCodeIn = filDirectCredit.wAgentCodeIn 
			WHERE
				al.wExpireYearMth = '' 
            AND
            	al.wLvlAgentCodeIn = @pAgentCodeIn
            GROUP BY
            	al.wAgentCodeIn
			), cteDirectCreditLevel AS (
				SELECT 
					al.wAgentCodeIn, wDirectCreditAgentLevel = MAX(dc.wAgentLevel)
				FROM 
					dbo.mAgentLevel al 
				INNER JOIN
					cteDirectAgent dc ON al.wLvlAgentCodeIn = dc.wAgentCodeIn
				WHERE
					al.wExpireYearMth = ''
				GROUP BY 
					al.wAgentCodeIn
			)

			INSERT INTO
				#sAgentGrouping (wAgentCodeIn, wLvlAgentCodeIn)
			SELECT
				dcal.wAgentCodeIn, wLvlDirectCreditAgentCodeIn = al.wLvlAgentCodeIn
			FROM
				cteDirectCreditLevel dcal
			INNER JOIN
				dbo.mAgentLevel al ON al.wAgentCodeIn = dcal.wAgentCodeIn AND al.wAgentLevel = dcal.wDirectCreditAgentLevel
			WHERE
				al.wExpireYearMth = ''
            GROUP BY
            	dcal.wAgentCodeIn, al.wLvlAgentCodeIn

        END 
	END  
    
	UPDATE grp SET
		wAgentLevel = ag.wAgentLevel,
		wGrpAgentCodeIn = al.wLvlAgentCodeIn
	FROM 
		#sAgentGrouping grp
	INNER JOIN 
		mAgent ag ON grp.wAgentCodeIn = ag.wAgentCodeIn
	INNER JOIN 
		mAgentLevel al ON al.wAgentCodeIn = grp.wAgentCodeIn AND al.wAgentLevel = ag.wAgentLevel - 1

	--SELECT * FROM #sAgentGrouping RETURN

    TRUNCATE TABLE #sAgentFilter
   	INSERT 
    	#sAgentFilter (wAgentCodeIn)
    SELECT wAgentCodeIn FROM #sAgentGrouping GROUP BY wAgentCodeIn ORDER BY wAgentCodeIn
    


    ----------------------------------------------------------------------------
    CREATE TABLE #sResult_IOU (
		wAgentCodeIn VARCHAR(14),
		wSite		NVARCHAR(50),
		wAmountHKD numeric(18,4),
		wOverdueHKD	numeric(18,4),
		wIOUOverdueHKD numeric(18,4),
		wFOverdueHKD numeric(18,4),
		wYOverdueHKD numeric(18,4),
		wNonOverdueHKD numeric(18,4),
		wIOUNonOverdueHKD numeric(18,4),
		wFNonOverdueHKD numeric(18,4),
		wYNonOverdueHKD numeric(18,4),
		wAlmostDueHKD numeric(18,4),
		wFreezeAmtHKD numeric(18,4),
		wDayPassed INT,
		wIOUCount INT,
		wOverdueCount INT,
		wLstIOUDateTime DATETIME,
		wLstOverDueDay INT,
		wIsHoldComm CHAR(1) NOT NULL DEFAULT 'N',
        UNIQUE(wAgentCodeIn, wSite)
    )
    CREATE CLUSTERED INDEX idx_tmp_sResult_IOU ON #sResult_IOU(wAgentCodeIn, wSite)

	CREATE TABLE #sResult_Penalty (
		wAgentCodeIn VARCHAR(14),
		wIOUPenalty	numeric(18,4),	
		wIOUPenaltyHKD numeric(18,4)
        UNIQUE(wAgentCodeIn)
    )
    CREATE CLUSTERED INDEX idx_tmp_sResult_Penalty ON #sResult_Penalty(wAgentCodeIn)

	IF (@pFirstCreditMarkerExpire = 'Y') BEGIN 
		
		INSERT INTO #sTmpLstMarkerAgent
		SELECT 
			ISNULL(s.wAgentCodeIn,n.wAgentCodeIn) AS wAgentCodeIn, 
			CASE WHEN (ISNULL(s.wCurDateTime,@sNow)) >  (ISNULL(n.wCurDateTime,@sNow)) THEN n.wCurDateTime ELSE s.wCurDateTime END AS wCurrDateTime ,
			CASE WHEN (ISNULL(s.wCurDateTime,@sNow)) >  (ISNULL(n.wCurDateTime,@sNow)) THEN 'N' ELSE 'S' END AS wType
		FROM 
			(
			SELECT iou.wAgentCodeIn,MIN(wCurDateTime) AS wCurDateTime,'N' AS wType 
			FROM 
				dbo.eIOUTran iou 
			INNER JOIN 
				(SELECT wAgentCodeIn,MIN(wUpdDt) AS wDateTime FROM dbo.eCreditTran WHERE wCreditAmt != 0 GROUP BY wAgentCodeIn)
				ec ON iou.wAgentCodeIn = ec.wAgentCodeIn AND iou.wCurDateTime >=  ec.wDateTime
			WHERE 
				RIGHT(wTranType,1) = 'O' 
			GROUP BY iou.wAgentCodeIn
			) n
		FULL JOIN
			(
			SELECT 
				iou.wAgentCodeIn,MIN(iou.wCurDateTime) AS wCurDateTime,'S' AS wType 
			FROM 
				dbo.eSpecialIOUTran iou 
			INNER JOIN 
				(SELECT wAgentCodeIn,MIN(wUpdDt) AS wDateTime FROM dbo.eCreditTran WHERE wCreditAmt != 0 GROUP BY wAgentCodeIn)
				ec ON iou.wAgentCodeIn = ec.wAgentCodeIn AND iou.wCurDateTime >=  ec.wDateTime
			WHERE 
				  RIGHT(wTranType,1) = 'O' AND wTranType NOT IN ('CWO','TSO')  
			GROUP BY iou.wAgentCodeIn
			) 			
			s ON s.wAgentCodeIn = n.wAgentCodeIn

		
				
		;WITH cteAgent AS (
			SELECT 
				iou.wAgentCodeIn 
			FROM 
				dbo.eIOUTran iou  
			INNER JOIN 
				#sTmpLstMarkerAgent ma ON iou.wAgentCodeIn = ma.wAgentCodeIn AND ma.wCurrDateTime = iou.wCurDateTime 
			LEFT JOIN 
				(SELECT wRefNo,MAX(wCurDateTime) AS wCurDateTime FROM eIOUTran WHERE RIGHT(wTranType,1) = 'R' GROUP BY wRefNo) iour ON iour.wRefNo = iou.wRefNo
			WHERE 
				RIGHT(wTranType,1) = 'O' AND ma.wType = 'N'
			AND 
			(
				(iou.wStatus = 'O' AND  DATEDIFF(DAY,DATEADD(DAY,wCreditDay - 1,iou.wCurDateTime),@sNow) > 0)
			OR
				( DATEDIFF(DAY,DATEADD(DAY,wCreditDay - 1,iour.wCurDateTime),iou.wCurDateTime) > 0)
			)

			UNION ALL

			SELECT 
				iou.wAgentCodeIn 
			FROM 
				dbo.eSpecialIOUTran iou  
			INNER JOIN 
					#sTmpLstMarkerAgent ma ON iou.wAgentCodeIn = ma.wAgentCodeIn AND ma.wCurrDateTime = iou.wCurDateTime
			LEFT JOIN 
				(SELECT wRefNo,MAX(wCurDateTime) AS wCurDateTime FROM dbo.eSpecialIOUTran WHERE RIGHT(wTranType,1) = 'R' GROUP BY wRefNo) iour ON iour.wRefNo = iou.wRefNo
			WHERE 
				RIGHT(wTranType,1) = 'O' AND ma.wType = 'S'
			AND 
			(
				(iou.wStatus = 'O' AND  DATEDIFF(DAY,DATEADD(DAY,wCreditDay - 1,iou.wCurDateTime),@sNow) > 0)
			OR
				( DATEDIFF(DAY,DATEADD(DAY,wCreditDay - 1,iour.wCurDateTime),ISNULL(iou.wCheckOutDateTime,iou.wCurDateTime)) > 0)
			)
		)

		INSERT INTO #sTmpLstFirstCreditMarkerExpireAgent
		SELECT 
			wAgentCodeIn
		FROM
			cteAgent
		GROUP BY wAgentCodeIn

	END 

    ;WITH  cteAgent AS(	
		SELECT 
			fil.wAgentCodeIn,	
			fil.wLvlAgentCodeIn
		FROM 
			mAgentIOU miou
		INNER JOIN
			#sAgentGrouping fil ON miou.wAgentCodeIn = fil.wAgentCodeIn 
		WHERE 
			(miou.wCheckOutDateTime IS NOT NULL)
		AND
			(miou.wOverdue = 'Y' OR (DATEDIFF(DAY, ISNULL(miou.wCheckOutDateTime,miou.wCurDateTime), CAST(@sNow AS DATE)) + 1 >= ISNULL(miou.wCreditDay, 0) - 2
						AND DATEDIFF(DAY, ISNULL(miou.wCheckOutDateTime,miou.wCurDateTime), CAST(@sNow AS DATE)) + 1 <= ISNULL(miou.wCreditDay, 0)))
		AND 
			(@pShowALL = 'Y' OR 
				CASE WHEN ISNULL(@pFreezeOnly,'N') = 'Y' THEN 
				CASE WHEN miou.wFreezeAmtHKD > 0 THEN 'Y' ELSE 'N' END ELSE 'N'	END 
				= ISNULL(@pFreezeOnly,'N')
			)
		AND 
			(@pShowALL = 'Y' OR miou.wBadDebt = ISNULL(@pBadDebtOnly,'N')
			--CASE WHEN ISNULL(@pBadDebtOnly,'N') = 'Y' THEN miou.wBadDebt ELSE 'N' END 
			-- = ISNULL(@pBadDebtOnly,'N')
		
			)
		GROUP BY 
			fil.wAgentCodeIn,
			fil.wLvlAgentCodeIn
	), cteSpecialIOUTran AS (
			SELECT  RowID, wSite = isnull(wSite,'') FROM dbo.eSpecialIOUTran esi 
			INNER JOIN
			cteAgent fil ON esi.wAgentCodeIn = fil.wAgentCodeIn
			WHERE esi.wType IN ('Y','F')
	),cteIOUALL AS (
		SELECT 
			wAgentCodeIn = fil.wLvlAgentCodeIn
			,wSite = ISNULL(wSite,'')
			,wAmountHKD = SUM(miou.wOutstanding *   scr.wFxRate)
			,wOverdueHKD = SUM(CASE WHEN miou.wOverdue = 'Y' THEN wOutstanding *   scr.wFxRate ELSE 0 END)
			,wIOUOverdueHKD = SUM(CASE WHEN miou.wOverdue = 'Y' AND wMType NOT IN ('Y','F') THEN wOutstanding *   scr.wFxRate ELSE 0 END)
			,wFOverdueHKD = SUM(CASE WHEN miou.wOverdue = 'Y' AND wMType IN ('F') THEN wOutstanding *   scr.wFxRate ELSE 0 END)
			,wYOverdueHKD = SUM(CASE WHEN miou.wOverdue = 'Y' AND wMType IN ('Y') THEN wOutstanding *   scr.wFxRate ELSE 0 END) 
			,wNonOverdueHKD = SUM(CASE WHEN miou.wOverdue = 'N' THEN wOutstanding *   scr.wFxRate ELSE 0 END)
			,wIOUNonOverdueHKD = SUM(CASE WHEN miou.wOverdue = 'N' AND wMType NOT IN ('Y','F') THEN wOutstanding *   scr.wFxRate ELSE 0 END)
			,wFNonOverdueHKD = SUM(CASE WHEN miou.wOverdue = 'N' AND wMType IN ('F') THEN wOutstanding *   scr.wFxRate ELSE 0 END)
			,wYNonOverdueHKD = SUM(CASE WHEN miou.wOverdue = 'N' AND wMType IN ('Y') THEN wOutstanding *   scr.wFxRate ELSE 0 END) 
			,wAlmostDueHKD = 
					SUM(CASE WHEN DATEDIFF(DAY, ISNULL(miou.wCheckOutDateTime,miou.wCurDateTime), CAST(@sNow AS DATE)) + 1 >= ISNULL(miou.wCreditDay, 0) - 2
						AND DATEDIFF(DAY, ISNULL(miou.wCheckOutDateTime,miou.wCurDateTime), CAST(@sNow AS DATE)) + 1 <= ISNULL(miou.wCreditDay, 0) THEN miou.wAmount - miou.wTotSetAmt *  scr.wFxRate ELSE 0 END)
			,wFreezeAmtHKD =SUM(ecf.wFreezeAmt)
			,wDayPassed = MAX(
			CASE WHEN miou.wMType IN ('Y','F')
			THEN  
				DATEDIFF(DAY, ISNULL(miou.wCheckOutDateTime,miou.wCurDateTime), @sNow) - ISNULL(miou.wCreditDay, 0) + 1
			ELSE
				DATEDIFF(DAY, miou.wCurDateTime, @sNow) - ISNULL(miou.wCreditDay, 0) + 1
			END
			)
			,wIOUCount = COUNT(*) 
			,wOverdueCount = COUNT(case when miou.wOverdue = 'Y' then 1 else null end)
			,wLstIOUDateTime = MAX(wCurDateTime)
			,wLstOverDueDay = MAX(DATEDIFF(DAY, CONVERT(DATE, ISNULL(miou.wCheckOutDateTime, miou.wCurDateTime)), @sNow) + 1 - miou.wCreditDay)
			,wHoldCommRMCount = SUM(CASE WHEN miou.wRollSource = 'HOLD_COMM' THEN 1 ELSE 0 end)
		FROM 
			mAgentIOU miou
		INNER JOIN
			cteAgent fil ON miou.wAgentCodeIn = fil.wAgentCodeIn
		LEFT JOIN 
			cteSpecialIOUTran spe ON spe.RowID = miou.wRefRID
		LEFT JOIN 
		(		
			SELECT 
				CASE WHEN @pShowSubsidiary = 'D' THEN wLvlAgentCodeIn ELSE  ecf.wIOUAgentCodeIn END  AS wAgentCodeIn,SUM((ecf.wFreezeAmt - wSettleAmt) *  scr.wFxRate) AS wFreezeAmt
			FROM 
				dbo.eCapitalTranFreezeDtl ecf
			INNER JOIN 
				#sAgentGrouping fil ON   CASE WHEN @pShowSubsidiary = 'D'  THEN ecf.wAgentCodeIn  ELSE ecf.wIOUAgentCodeIn  END  = fil.wAgentCodeIn
			LEFT JOIN 
				#sCurrRate scr ON ecf.wCurrCode = scr.wCurrCode
			GROUP BY CASE WHEN @pShowSubsidiary = 'D' THEN wLvlAgentCodeIn ELSE  ecf.wIOUAgentCodeIn END 
			) as
			
			 ecf ON miou.wAgentCodeIn = ecf.wAgentCodeIn
			
		LEFT JOIN #sCurrRate scr ON miou.wCurrCode = scr.wCurrCode
		WHERE 
			(miou.wCheckOutDateTime IS NOT NULL)
		AND
			(ISNULL(miou.wBadDebt, 'N') = 'N' OR @pShowALL = 'Y' OR ISNULL(@pBadDebtOnly,'N') = 'Y')
		AND
			CASE WHEN ISNULL(@pBadDebtOnly,'N') = 'Y' THEN miou.wBadDebt ELSE 'N' END 
			 = ISNULL(@pBadDebtOnly,'N')      
		--AND
			--(miou.wOverdue = 'Y' OR (DATEDIFF(DAY, miou.wCurDateTime, CAST(@sNow AS DATE)) >= ISNULL(miou.wCreditDay, 0) - 2
			--			AND DATEDIFF(DAY, miou.wCurDateTime, CAST(@sNow AS DATE)) < ISNULL(miou.wCreditDay, 0)))
		GROUP BY 
			fil.wLvlAgentCodeIn
			, wSite
	)	
	INSERT INTO #sResult_IOU
	        ( wAgentCodeIn ,
			  wSite,
	          wAmountHKD ,
	          wOverdueHKD ,
			  wIOUOverdueHKD,
			  wFOverdueHKD,
			  wYOverdueHKD,
			  wNonOverdueHKD,
			  wIOUNonOverdueHKD,
			  wFNonOverdueHKD,
			  wYNonOverdueHKD,
	          wAlmostDueHKD ,
			  wFreezeAmtHKD ,
	          wDayPassed ,
	          wIOUCount ,
	          wOverdueCount,
			  wLstIOUDateTime,
			  wLstOverDueDay,
			  wIsHoldComm
	        )
		SELECT
			wAgentCodeIn,
			wSite = ISNULL(wSite,''),
			wAmountHKD = SUM(wAmountHKD),

			wOverdueHKD = SUM(wOverdueHKD),
			wIOUOverdueHKD = SUM(wIOUOverdueHKD),
			wFOverdueHKD = SUM(wFOverdueHKD),
			wYOverdueHKD = SUM(wYOverdueHKD),

			wNonOverdueHKD = SUM(wNonOverdueHKD),
			wIOUNonOverdueHKD = SUM(wIOUNonOverdueHKD),
			wFNonOverdueHKD = SUM(wFNonOverdueHKD),
			wYNonOverdueHKD = SUM(wYNonOverdueHKD),

			wAlmostDueHKD = SUM(wAlmostDueHKD),
			wFreezeAmtHKD	= SUM(wFreezeAmtHKD),
			wDayPassed = MAX(wDayPassed),
			wIOUCount = SUM(wIOUCount),
			wOverdueCount = SUM(wOverdueCount),
			wLstIOUDateTime = MAX(wLstIOUDateTime),
			wLstOverDueDay = MAX(wLstOverDueDay),
			wIsHoldComm	= MAX(CASE WHEN wHoldCommRMCount > 0 THEN 'Y' ELSE 'N' END)
		FROM cteIOUALL 
		GROUP BY wAgentCodeIn
		, wSite
		ORDER BY wAgentCodeIn
		--RETURN
	;WITH cteIOUPenaltyALL AS (
		SELECT 
        	wAgentCodeIn = fil.wLvlAgentCodeIn,
			wIOUPenalty = SUM(ISNULL(ip.wCurPenalty,0)- ISNULL(ip.wTotSettleAmt,0)),
			wIOUPenaltyHKD = SUM(ISNULL(ip.wCurPenaltyHKD,0)- ISNULL(ip.wTotSettleAmtHKD,0))
		FROM 
        	eIOUPenalty (nolock) ip 
		INNER JOIN
			#sAgentGrouping fil ON ip.wAgentCodeIn = fil.wAgentCodeIn
        WHERE 
        	ip.wActionType = '' AND ip.wDisable_Current != 1 AND ip.wDisable_Permanent != 1 AND ip.wStatus = 'O'
        GROUP BY
        	fil.wLvlAgentCodeIn
    )

	INSERT INTO #sResult_Penalty
	        ( wAgentCodeIn ,
	          wIOUPenalty ,
	          wIOUPenaltyHKD
	        )
	SELECT
		wAgentCodeIn,
		wIOUPenalty		= SUM(wIOUPenalty),
		wIOUPenaltyHKD	= SUM(wIOUPenaltyHKD)
	FROM 
		cteIOUPenaltyALL 
	GROUP BY 
		wAgentCodeIn	
	ORDER BY 
		wAgentCodeIn

	---------------------------------------------------------------------------------
	;WITH cteFilterOutAgent AS (
		SELECT 
			miou.wAgentCodeIn
		FROM 
			mAgentIOU miou
		WHERE 
			(miou.wBadDebt = 'Y' OR miou.wFreezeAmtHKD > 0) 
		GROUP BY 
			miou.wAgentCodeIn
	)



	-- Insert Agent has panelty without iou
	INSERT INTO #sResult_IOU
	        ( wAgentCodeIn ,
			  wSite,
	          wAmountHKD ,
	          wOverdueHKD ,
			  wIOUOverdueHKD,
			  wFOverdueHKD,
			  wYOverdueHKD,
			  wNonOverdueHKD,
			  wIOUNonOverdueHKD,
			  wFNonOverdueHKD,
			  wYNonOverdueHKD,
	          wAlmostDueHKD ,
			  wFreezeAmtHKD,
	          wDayPassed ,
	          wIOUCount ,
	          wOverdueCount,
			  wIsHoldComm
	        )
	SELECT 
		wAgentCodeIn = ioup.wAgentCodeIn,
		wSite = ISNULL(iou.wSite,''),
	    wAmountHKD		= 0,
	    wOverdueHKD		= 0,
		wIOUOverdueHKD = 0,
		wFOverdueHKD = 0,
		wYOverdueHKD = 0,
		wNonOverdueHKD = 0,
		wIOUNonOverdueHKD = 0,
		wFNonOverdueHKD = 0,
		wYNonOverdueHKD = 0,
	    wAlmostDueHKD	= 0,
		wFreezeAmtHKD	= 0,
	    wDayPassed		= 0,
	    wIOUCount		= 0,
	    wOverdueCount	= 0,
		'N'
	FROM 
		(SELECT ioup.* 
		 FROM 
			#sResult_Penalty ioup
		 LEFT JOIN 
			cteFilterOutAgent ag
		 ON  
			ioup.wAgentCodeIn = ag.wAgentCodeIn
		 WHERE 
			ag.wAgentCodeIn IS NULL       
		 AND 
			ISNULL(@pBadDebtOnly,'N') = 'N'
		 AND  
			ISNULL(@pFreezeOnly,'N') = 'N' 
		) ioup
	LEFT JOIN 
		#sResult_IOU iou 
	ON 
		ioup.wAgentCodeIn = iou.wAgentCodeIn 
	WHERE 
		iou.wAgentCodeIn IS NULL
	AND
		ioup.wIOUPenaltyHKD > 0   
	AND 
		ISNULL(@pBadDebtOnly,'N') = 'N'
	AND  
		ISNULL(@pFreezeOnly,'N') = 'N'
	---------------------------------------------------------------------------------

	CREATE TABLE #sLabel (
		wAgentCodeIn VARCHAR(14)
		,wLabel VARCHAR(20)
		,wSeq INT
		,wColorA VARCHAR(20)
		,wColorB VARCHAR(20)
		,wTitle NVARCHAR(100)
		,wTextColor VARCHAR(20)
		)

	INSERT INTO #sLabel
	EXEC [spq].[GetAgentLabel] ''


	-- 轉換LABEL 用作 FILTER
	;WITH cteLabel AS(
		SELECT * FROM dbo.fnSplit(ISNULL(@pLabel,''),',')
	), cteContactDtl AS (
		SELECT 
			dtla.wRefNo,
			wFailCount = SUM(CASE WHEN dtla.wLabel = 'FAILSOLUTION' THEN wCount ELSE 0 END),
			wDisConnectCount = SUM(CASE WHEN dtla.wLabel = 'DISCONNECT' THEN wCount ELSE 0 END),
			wSuccessCount = SUM(CASE WHEN dtla.wLabel = 'SOLUTION' THEN wCount ELSE 0 END)
		FROM 
			eCreditControlContactDtl (nolock) dtla
		INNER JOIN 
			(SELECT wLabel,wRefNo,MAX(wUpdDt) AS wUpdDt
		FROM eCreditControlContactDtl
		GROUP BY wLabel	,wRefNo) dtlb
		ON dtla.wLabel = dtlb.wLabel
			AND dtla.wRefNo = dtlb.wRefNo
			AND dtla.wUpdDt = dtlb.wUpdDt
		GROUP BY dtla.wRefNo
		
	), cteLastContact AS (
		SELECT
        	ccc.wAgentCodeIn, 
			wSeq = MAX(ccc.wSeq),
			--wLatestContactDT = MAX(ccc.wContactDate), 
			wLatestReminderDt = MAX(ccc.wFollowDateTime),
			-- 拎最近一次
			wFirstFollowDt = MIN(CASE WHEN DATEDIFF(DAY,@sNow,ccc.wFollowDateTime) >= 0 THEN ccc.wFollowDateTime ELSE NULL END),	
			wFirstAppointmentDt = MIN(CASE WHEN DATEDIFF(DAY,@sNow,ccc.wAppointmentDate) >= 0 THEN ccc.wAppointmentDate ELSE NULL END),		
			wFirstSolutionExpDt = MIN(CASE WHEN DATEDIFF(DAY,@sNow,ccc.wSolutionExpDate) >= 0 THEN ccc.wSolutionExpDate ELSE NULL END),	
			-- 拎大過今日最近一次
			wFirstActiveFollowDt = MIN(CASE WHEN DATEDIFF(DAY,@sNow,ccc.wFollowDateTime) > 0 THEN ccc.wFollowDateTime ELSE NULL END),	
			wFirstActiveAppointmentDt = MIN(CASE WHEN DATEDIFF(DAY,@sNow,ccc.wAppointmentDate) > 0 THEN ccc.wAppointmentDate ELSE NULL END),		
			wFirstActiveSolutionExpDt = MIN(CASE WHEN DATEDIFF(DAY,@sNow,ccc.wSolutionExpDate) > 0 THEN ccc.wSolutionExpDate ELSE NULL END)	
		FROM
        	eCreditControlContact (nolock) ccc
		INNER JOIN 
			eCreditControlCase (nolock) cCase
		ON 
			ccc.wRefNo = cCase.wRefNo  
		WHERE
        	ccc.wStatus = 'A'
		AND
			cCase.wStatus = 'A'
		GROUP BY
        	ccc.wAgentCodeIn
	), cteLastContactDT AS (
		SELECT cc.*
			,wLatestContactDT = ccc.wContactDate
		FROM 
			cteLastContact cc
		INNER JOIN 
			eCreditControlContact(NOLOCK) ccc
		ON 
			ccc.wAgentCodeIn = cc.wAgentCodeIn
		AND 
			ccc.wSeq = cc.wSeq
 
	), cteContact AS (
		SELECT 
			ccc.wAgentCodeIn, cc.wLatestContactDT, cc.wLatestReminderDt, wFirstFollowDt,wFirstAppointmentDt,wFirstSolutionExpDt,
			wFirstActiveFollowDt,wFirstActiveAppointmentDt,wFirstActiveSolutionExpDt,
			--wLabelCount = (SELECT COUNT(*) FROM eCreditControlContactDtl (nolock) cccd INNER JOIN cteLabel cl ON cccd.wLabel = cl.item WHERE cccd.wContactRID = ccc.RowID),
			wLabelCount = (SELECT COUNT(*) FROM #sLabel (nolock) cccd INNER JOIN cteLabel cl ON cccd.wLabel = cl.item WHERE cccd.wAgentCodeIn = ccc.wAgentCodeIn),
			--wHasAppointment = (SELECT COUNT(*) FROM eCreditControlContact (nolock) Subccc WHERE Subccc.wRefNo = ccc.wRefNo AND wAppointmentDate >= @sNow),
			wAppointmentCount = (SELECT COUNT(*) FROM eCreditControlContact (nolock) Subccc WHERE Subccc.wRefNo = ccc.wRefNo AND wAppointmentDate <= @sNow),
			wFailCount = dtl.wFailCount,
			wDisConnectCount = dtl.wDisConnectCount,
			wSuccessCount = dtl.wSuccessCount,
			wHoldCommCount = (SELECT COUNT(*) FROM eCreditControlContactDtl (nolock) cccd WHERE cccd.wContactRID = ccc.RowID AND cccd.wLabel = 'HOLDCOMM'),
			ccc.wAppointmentStatus, 
			wHasPlan = CASE WHEN LEN(ccc.wSolution) > 1 
			AND (SELECT COUNT(*) FROM #sLabel WHERE wAgentCodeIn = fil.wAgentCodeIn AND wLabel IN ('FAILSOLUTION','REALLOCATE','BLACKLIST') ) = 0 
			THEN 'Y' ELSE 'N' END,
			wCurDateTime, wResponse, wRemark, wFollowDateTime,wStatus, wSolution, 
			wLabel = SUBSTRING((SELECT ',' + mlu.wTitle 
						FROM #sLabel cccd
						INNER JOIN dbo.mLookUp mlu ON mlu.wCode = cccd.wLabel AND mlu.wType = 'CCCONTACTLABEL' 
						WHERE cccd.wAgentCodeIn = fil.wAgentCodeIn
						FOR XML PATH('')),2,1000),
			ccc.wType,ccc.wResponseStatus,ccc.wCannotContactDate
		
		FROM 
			eCreditControlContact (nolock) ccc
		INNER JOIN
			#sAgentFilter fil ON ccc.wAgentCodeIn = fil.wAgentCodeIn
		INNER JOIN 
    		cteLastContactDT cc
		ON 
			ccc.wAgentCodeIn = cc.wAgentCodeIn 
		AND 
			ccc.wSeq = cc.wSeq	
		LEFT JOIN 
			cteContactDtl dtl
		ON
			ccc.wRefNo = dtl.wRefNo		
    ), cteAgentBal AS (
    	SELECT 
        	wAgentCodeIn = fil.wLvlAgentCodeIn,
			wHoldChipAmtHKD = SUM(ab.wHoldChipAmt * CASE WHEN ab.wCurrCode = 'HKD' THEN 1 ELSE cur.wFxRate END),
            wStoreCashChipHKD = SUM(ab.wStoreCashChip * CASE WHEN ab.wCurrCode = 'HKD' THEN 1 ELSE cur.wFxRate END),
            wStoreChipHKD = SUM(ab.wStoreChip * CASE WHEN ab.wCurrCode = 'HKD' THEN 1 ELSE cur.wFxRate END)
        FROM
        	mAgentBal (nolock) ab
		INNER JOIN
			#sAgentGrouping fil ON ab.wAgentCodeIn = fil.wAgentCodeIn
        LEFT JOIN
        	dbo.fnGetCurrList('', 'HKD', '', '', '') cur ON ab.wCurrCode = cur.wCurr
        GROUP BY
        	fil.wLvlAgentCodeIn
	), cteCredit AS (
    	SELECT
        	ct.wAgentCodeIn,
            wCapitalAmt = SUM(ISNULL(wCapitalAmt, 0) * cur.wFxRate), 
            wCreditAmt = SUM(ISNULL(wCreditAmt, 0) * cur.wFxRate), 
            wMthInterestAmt = SUM(ISNULL(wMthInterestAmt, 0) * cur.wFxRate), 
            wCreditCapitalAmt = SUM(ISNULL(wCreditCapitalAmt, 0) * cur.wFxRate), 
            wMasterCasinoCreditAmt = SUM(ISNULL(wMasterCasinoCreditAmt, 0) * cur.wFxRate),
			wCreditExpDay = MAX(DATEDIFF(DAY,@sNow,DATEADD(DAY,ct.wCreditDay,ct.wCreateDate)))
        FROM
        	eCreditTran (nolock) ct
		INNER JOIN
			#sAgentFilter fil ON ct.wAgentCodeIn = fil.wAgentCodeIn
        LEFT JOIN
        	dbo.fnGetCurrList('', 'HKD', '', '', '') cur ON ct.wCurrCode = cur.wCurr
        WHERE
        	ct.wStatus = 'O'
        GROUP BY
        	ct.wAgentCodeIn
    ), cteCommALL AS (
		SELECT
			wAgentCodeIn = fil.wLvlAgentCodeIn,
			wOutStandingCommAmt = SUM(ISNULL(wCommissionCutoff,0) * cur.wFxRate)
		FROM
			eSettleTran (nolock) st
		INNER JOIN
			#sAgentGrouping fil ON st.wAgentCodeIn = fil.wAgentCodeIn
		LEFT JOIN
        	dbo.fnGetCurrList('', 'HKD', '', '', '') cur ON st.wCurrCode = cur.wCurr
		WHERE
			wStatus = 'O'
		AND
			wCurDateTime > DATEADD(MONTH ,-6, @sNow)
		AND 
			ISNULL(wCommissionCutoff,0) * cur.wFxRate > 0
		GROUP BY
			fil.wLvlAgentCodeIn
    ), cteComm AS (
		SELECT TOP 1000000
			wAgentCodeIn, 
			wOutStandingCommAmt = SUM(wOutStandingCommAmt) 
		FROM 
			cteCommALL 
		GROUP BY 
			wAgentCodeIn
		ORDER BY wAgentCodeIn
	), cteAgentExt AS (
		SELECT TOP 1000000
			ae.wAgentCodeIn
			,wOutsideCreditRemark
			,wIntroducerCredit
			,wUpdBy
			,wUpdDt
			,wStopM
			,wStopSettleTran
			,wCreditBlackList
			,wLastSettleDt
			,wLastOverdueSettleDt
			,CASE WHEN ISNULL(@pOnlyOverdue,'N') = 'N' THEN DATEDIFF(DAY,wLastSettleDt,@sNow) ELSE DATEDIFF(DAY,wLastOverdueSettleDt,@sNow) END AS wLastSettleDay
			,wSmallAmount
		FROM
			mAgentExt ae
		INNER JOIN
			#sAgentFilter fil ON ae.wAgentCodeIn = fil.wAgentCodeIn
		ORDER BY 
        	ae.wAgentCodeIn
	--),	cteFreeze AS (
	--	--SELECT wIOUAgentCodeIn AS wAgentCodeIn,
	--	--	SUM(ISNULL(wFreezeAmt, 0) - ISNULL(wSettleAmt, 0)) AS wFreezeAmt
	--	--FROM eCapitalTranFreezeDtl ctf
	--	--INNER JOIN
	--	--	#sAgentFilter fil ON ctf.wAgentCodeIn = fil.wAgentCodeIn
	--	--WHERE 
	--	--	wFreezeAmt - wSettleAmt > 0
	--	--GROUP BY 
	--	--	wIOUAgentCodeIn
	--		SELECT 
	--			CASE WHEN @pShowSubsidiary = 'D' THEN wLvlAgentCodeIn ELSE  ecf.wIOUAgentCodeIn END  AS wAgentCodeIn,SUM((ecf.wFreezeAmt - wSettleAmt) *  scr.wFxRate) AS wFreezeAmt
	--		FROM 
	--			dbo.eCapitalTranFreezeDtl ecf
	--		INNER JOIN 
	--			#sAgentGrouping fil ON   CASE WHEN @pShowSubsidiary = 'D'  THEN ecf.wAgentCodeIn  ELSE ecf.wIOUAgentCodeIn  END  = fil.wAgentCodeIn
	--		LEFT JOIN 
	--			#sCurrRate scr ON ecf.wCurrCode = scr.wCurrCode
	--		WHERE 
	--			wFreezeAmt - wSettleAmt > 0
	--		GROUP BY CASE WHEN @pShowSubsidiary = 'D' THEN wLvlAgentCodeIn ELSE  ecf.wIOUAgentCodeIn END 
	), cteAgentFreeze AS (	
		-- 凍結借貸存款卡
		SELECT
        	wAgentCodeIn = al.wLvlAgentCodeIn,
            wFreezeAmtHKD = SUM(CASE WHEN ab.wAgentCodeIn = al.wLvlAgentCodeIn THEN ab.wFreezeAmt * CASE WHEN ab.wCurrCode = 'HKD' THEN 1 ELSE scr.wFxRate END ELSE 0 END),
            wFreezeAmtLineHKD = SUM(ab.wFreezeAmt * CASE WHEN ab.wCurrCode = 'HKD' THEN 1 ELSE scr.wFxRate END)
		FROM 
        	dbo.mAgentBal ab
        INNER JOIN
        	dbo.mAgentLevel al ON ab.wAgentCodeIn = al.wAgentCodeIn
       LEFT JOIN #sCurrRate scr ON ab.wCurrCode = scr.wCurrCode
        WHERE
        	al.wLvlAgentCodeIn IN (SELECT wLvlAgentCodeIn FROM #sAgentGrouping GROUP BY wLvlAgentCodeIn)
        AND
        	al.wExpireYearMth = ''
        GROUP BY
        	al.wLvlAgentCodeIn 
	), cteAgentIsFreezed AS (	
		-- 被上線凍M 之金額
		SELECT
        	wAgentCodeIn = al.wLvlAgentCodeIn,
            wIsFreezedAmtHKD = SUM(CASE WHEN ectd.wIOUAgentCodeIn = al.wLvlAgentCodeIn THEN (ectd.wFreezeAmt - ectd.wSettleAmt) * CASE WHEN ectd.wCurrCode = 'HKD' THEN 1 ELSE scr.wFxRate END ELSE 0 END),
            wIsFreezedAmtLineHKD = SUM((ectd.wFreezeAmt - ectd.wSettleAmt) * CASE WHEN ectd.wCurrCode = 'HKD' THEN 1 ELSE scr.wFxRate END)
		FROM 
        	dbo.eCapitalTranFreezeDtl ectd
        INNER JOIN
        	dbo.mAgentLevel al ON ectd.wIOUAgentCodeIn = al.wAgentCodeIn
		LEFT JOIN #sCurrRate scr ON ectd.wCurrCode = scr.wCurrCode
        WHERE
        	al.wLvlAgentCodeIn IN (SELECT wLvlAgentCodeIn FROM #sAgentGrouping GROUP BY wLvlAgentCodeIn)
        AND
        	al.wExpireYearMth = ''
        GROUP BY
        	al.wLvlAgentCodeIn 

	),cteCreditMarker AS (
		SELECT wAgentCodeIn FROM eCreditMarker
		WHERE wDate IN 
		(SELECT TOP 1 wDate FROM eCreditMarker GROUP BY wDate  ORDER BY wDate DESC )
		AND eCreditMarker.wCreditAmt = eCreditMarker.wCheckedAmt
	),
	--評估記錄 
	cteLastCrCtrlAssess as (
		select 
			ass.wAgentCodeIn, max(wUpdDt) as wUpdDt
		from 
			dbo.eCreditControlAssess ass with (nolock)
		inner join 			  
			#sAgentGrouping fil ON ass.wAgentCodeIn = fil.wAgentCodeIn 
		where 
			ass.wStatus='A'
		group by 
			ass.wAgentCodeIn
	),
	cteAssessRemark as (
		Select cr.wAgentCodeIn, cr.wRemark 
		from 
			dbo.eCreditControlAssess cr with (nolock)
		inner join 
			cteLastCrCtrlAssess crLast on cr.wAgentCodeIn=cr.wAgentCodeIn 							
											and cr.wUpdDt=crLast.wUpdDt 
	),
	--利息問題
	cteLastCrCtrlPenaltyProblem as (
		select 
			cr.wAgentCodeIn, max(wUpdDt) as wUpdDt 
		from 
			dbo.eCreditControlPenaltyProblem cr with (nolock)
		inner join 			  
			#sAgentGrouping fil ON cr.wAgentCodeIn = fil.wAgentCodeIn 
		group by
			cr.wAgentCodeIn
	),	
	ctePenaltyProblemRemark as (
		Select 
			cr.wAgentCodeIn, wPenaltyProblem
		from 
			dbo.eCreditControlPenaltyProblem cr with (nolock)
		inner join 
			cteLastCrCtrlPenaltyProblem crLast on crLast.wAgentCodeIn=cr.wAgentCodeIn 
													and crLast.wUpdDt =cr.wUpdDt
	), 
	--臨時額記錄
	cteLastCrCtrlTmpCredit as (
		select 
			cr.wAgentCodeIn, max(wUpdDt) as wUpdDt 
		from 
			dbo.eCreditControlTmpCredit cr with (nolock)
		inner join 			  
			#sAgentGrouping fil ON cr.wAgentCodeIn = fil.wAgentCodeIn 
		group by
			cr.wAgentCodeIn
	),	
	cteTmpCreditRemark as (
		Select 
			cr.wAgentCodeIn, cr.wRemark 
		from 
			dbo.eCreditControlTmpCredit cr with (nolock)
		inner join 
			cteLastCrCtrlPenaltyProblem crLast on crLast.wAgentCodeIn=cr.wAgentCodeIn 
													and crLast.wUpdDt =cr.wUpdDt
	), cteDayPassed AS (
		SELECT 
			stgll.wLvlAgentCodeIn AS wAgentCodeIn,
			ROW_NUMBER() OVER (PARTITION BY stgll.wLvlAgentCodeIn ORDER BY miou.wCurDateTime) AS wSeq,
			CASE WHEN miou.wMType IN ('Y','F')
			THEN  
				DATEDIFF(DAY, ISNULL(miou.wCheckOutDateTime,miou.wCurDateTime), @sNow) - ISNULL(miou.wCreditDay, 0) + 1
			ELSE
				DATEDIFF(DAY, miou.wCurDateTime, @sNow) - ISNULL(miou.wCreditDay, 0) + 1
			END AS wDayPassed
		FROM dbo.mAgentIOU miou
		LEFT JOIN dbo.eCapitalTranFreezeDtl ectfd
			ON ectfd.wIOUAgentCodeIn = miou.wAgentCodeIn
			AND miou.wRefNo = ectfd.wIOURefNo	
		INNER JOIN #sAgentGrouping stgll
			ON stgll.wAgentCodeIn = miou.wAgentCodeIn
		WHERE 
			(stgll.wLvlAgentCodeIn = @pAgentCodeIn OR @pAgentCodeIn = '')
			AND (miou.wOutstanding - (ISNULL(ectfd.wFreezeAmt, 0) - ISNULL(ectfd.wSettleAmt, 0))) > 0
			AND ((ISNULL(ectfd.wFreezeAmt, 0) - ISNULL(ectfd.wSettleAmt, 0)) > 0 OR ectfd.wFreezeAmt IS NULL)
	),
	cteDayPassedWithFreeze AS (
		-- 扣除凍結數後的最長天期
		SELECT DISTINCT * FROM cteDayPassed cdp
		WHERE wSeq = 1
	)
	
	INSERT INTO #RtnTable (
		wAgentSort
		,wSort1 								
		,wUpAgentLstOverDueDay 				
		,wAgentCodeIn
		,wAmountHKD
		,wStdOutstandingExpire 				
		,wStdNonOutstandingExpire 			
		,wOperationOutstandingExpire 		
		,wOperationNonOutstandingExpire 		
		,wForeignnOutstandingExpire 			
		,wForeignNonOutstandingExpire 	
			
		,wForeignDetailOutstandingExpire 	
		,wForeignDetailOutstandingNonExpire 
			
		,wTotCreditAmt
		--,wFreezeAmt
		,wIsFreezedAmtHKD
		,wFreezeStoreAmtHKD
		,wFreezeStoreAmtLineHKD
		,wPenalty 		
		,wPenaltyHKD

		,wAgentCode 							
		,wAgentCName 						
		,wAgentCode_Display					
		,wUpAgentCodeIn 						
		,wUpAgentCode 						
		,wUpAgentCName 						
		,wUpAgentCode_Display 				
		,wGrpAgentCodeIn 					
		,wGrpAgentCode 						
		,wGrpAgentCName 						
		,wGrpAgentCode_Display 				
		,wCreateDate 						
		,wResponse 							
		,wRemark 							
		,wPaymentMethod 						
		,wPaymentRemark 						
		,wRemind 							
		,wStatus 							
		,wDelayCount 						
		,wLstIOUDateTime 					
		,wLstOverDueDay 						
		,wFollowDate									
		,wSite
		,wIsBookmark
		,wIsAttention
		,wIsGroup
		,wAppointmentCount
		,wFailCount
		,wDisConnectCount
		,wDayPassed
		,wLastSettleDay
		,wOverdueHKD
		,wFirstAppointmentDt
		,wFirstFollowDt
		,wFirstSolutionExpDt
		,wHoldCommCount
		,wOverdueOrderPc
		,wOverdueAmtPc
		,wCreditExpDay
		,wAppointmentStatus
		,wHasPlan
		,wAssessRemark
		,wPenaltyProblemRemark
		,wTmpCreditRemark
		)
    SELECT
		0 
		,0
		,0
		,iou.wAgentCodeIn
		,iou.wAmountHKD
		,wStdOutstandingExpire = iou.wIOUOverdueHKD / 10000	
		,wStdNonOutstandingExpire = iou.wIOUNonOverdueHKD / 10000				
		,wOperationOutstandingExpire = iou.wYOverdueHKD	/ 10000
		,wOperationNonOutstandingExpire = iou.wYNonOverdueHKD / 10000	
		,wForeignnOutstandingExpire = iou.wFOverdueHKD / 10000
		,wForeignNonOutstandingExpire = iou.wFNonOverdueHKD / 10000
				
		,wForeignDetailOutstandingExpire =( iou.wYOverdueHKD	 + iou.wFOverdueHKD	) / 10000
		,wForeignDetailOutstandingNonExpire = (iou.wYNonOverdueHKD + iou.wFNonOverdueHKD) / 10000

		,wTotCreditAmt = (ISNULL(ct.wCapitalAmt, 0) + ISNULL(ct.wCreditAmt, 0) + ISNULL(ct.wMthInterestAmt, 0) + ISNULL(ct.wCreditCapitalAmt, 0) + ISNULL(ct.wMasterCasinoCreditAmt, 0))/ 10000
		--,wFreezeAmt = ISNULL(f.wFreezeAmt, 0)/ 10000
		,wIsFreezedAmtHKD = CASE WHEN @pShowSubsidiary in ('D', 'S') THEN ISNULL(aif.wIsFreezedAmtLineHKD, 0)  ELSE  ISNULL(aif.wIsFreezedAmtHKD, 0) END / 10000
        ,wFreezeStoreAmtHKD = CASE WHEN @pShowSubsidiary in ('D', 'S') THEN ISNULL(af.wFreezeAmtLineHKD, 0)  ELSE  ISNULL(af.wFreezeAmtHKD, 0) END / 10000
        ,wFreezeStoreAmtLineHKD = ISNULL(af.wFreezeAmtLineHKD, 0) / 10000
		,wPenalty = ISNULL(ioup.wIOUPenaltyHKD, 0) / 10000
		,wPenaltyHKD = ISNULL(ioup.wIOUPenaltyHKD, 0) /10000

		,wAgentCode = a.wAgentCode							
		,wAgentCName = a.wCName 						
		,wAgentCode_Display = a.wAgentCode_DisPlay					
		,wUpAgentCodeIn = lvA.wAgentCodeIn						
		,wUpAgentCode = lvA.wAgentCode						
		,wUpAgentCName = lvA.wCName						
		,wUpAgentCode_Display = lvA.wAgentCode_DisPlay				
		,wGrpAgentCodeIn = GrpA.wAgentCodeIn					
		,wGrpAgentCode = GrpA.wAgentCode						
		,wGrpAgentCName = GrpA.wCName						
		,wGrpAgentCode_Display = GrpA.wAgentCode_DisPlay				
		,wCreateDate = c.wCurDateTime						
		,wResponse = ISNULL(c.wResponse,'')				
		,wRemark = ISNULL(c.wRemark,'')							
		,wPaymentMethod = c.wSolution					
		,wPaymentRemark = c.wLabel						
		,wRemind = NULL 							
		,wStatus = c.wStatus  							
		,wDelayCount = NULL 						
		,wLstIOUDateTime = iou.wLstIOUDateTime 					
		--,wLstOverDueDay = ISNULL(iou.wLstOverDueDay,0)
		,wLstOverDueDay = CASE WHEN @pWithoutFreezeAmt = 'Y' AND @pShowSubsidiary = 'D' THEN ISNULL(cdwf.wDayPassed, 0) ELSE ISNULL(iou.wLstOverDueDay,0) END
		,wFollowDate = c.wFollowDateTime	
		--,wSite = NULL								
		,wSite = ml.wTitle 

		,wIsBookmark = CASE WHEN bk.wBookmarkTeam IS NOT NULL THEN 'Y' ELSE 'N' END
		,wIsAttention = CASE WHEN bkb.wBookmarkTeam IS NOT NULL THEN 'Y' ELSE 'N' END
		,wIsGroup = CASE WHEN bkg.wBookmarkTeam IS NOT NULL THEN 'Y' ELSE 'N' END

		,c.wAppointmentCount	
		,c.wFailCount
		,c.wDisConnectCount
		--,wDayPassed
		,wDayPassed = CASE WHEN @pWithoutFreezeAmt = 'Y' AND @pShowSubsidiary = 'D' THEN cdwf.wDayPassed ELSE iou.wDayPassed END
		,wLastSettleDay = ISNULL(wLastSettleDay,0)
		,wOverdueHKD / 10000
		,wFirstAppointmentDt
		,wFirstFollowDt
		,wFirstSolutionExpDt
		,wHoldCommCount
		,wOverdueOrderPc = CASE WHEN iou.wIOUCount = 0 THEN 0 ELSE (iou.wOverdueCount / CAST(iou.wIOUCount AS FLOAT)) * 100 END
		,wOverdueAmtPc = CASE WHEN iou.wAmountHKD = 0 THEN 0 ELSE (iou.wOverdueHKD / CAST(iou.wAmountHKD AS FLOAT)) * 100 END 
		,wCreditExpDay = ISNULL(wCreditExpDay,0)
		,wAppointmentStatus = ISNULL(wAppointmentStatus,'')
		,wHasPlan = ISNULL(wHasPlan,'')
		,wAssessRemark=isnull(crAssess.wRemark,'')
		,wPenaltyProblemRemark=isnull(crPenaltyRemark.wPenaltyProblem,'')
		,wTmpCreditRemark = isnull(crTmpCreditRemark.wRemark,'')
    FROM
    	#sResult_IOU iou
    INNER JOIN
    	mAgent a ON iou.wAgentCodeIn = a.wAgentCodeIn
	INNER JOIN
		#sAgentGrouping Grp ON iou.wAgentCodeIn = Grp.wAgentCodeIn  
	INNER JOIN
		mAgent lvA ON Grp.wLvlAgentCodeIn = lvA.wAgentCodeIn  
	INNER JOIN
		mAgent GrpA ON Grp.wGrpAgentCodeIn = GrpA.wAgentCodeIn
    LEFT JOIN
    	cteAgentExt ae ON iou.wAgentCodeIn = ae.wAgentCodeIn
	LEFT JOIN
    	cteComm comm ON iou.wAgentCodeIn = comm.wAgentCodeIn
    LEFT JOIN
    	cteCredit ct ON iou.wAgentCodeIn = ct.wAgentCodeIn
    LEFT JOIN
    	eCreditControlBookmark bk ON bk.wAgentCodeIn = iou.wAgentCodeIn AND bk.wType = 'AGENT' AND bk.wActive = 'A' AND wBookmarkTeam = 'A'
	LEFT JOIN
    	eCreditControlBookmark bkb ON bkb.wAgentCodeIn = iou.wAgentCodeIn AND bkb.wType = 'AGENT' AND bkb.wActive = 'A' AND bkb.wBookmarkTeam = 'B'
	LEFT JOIN
    	eCreditControlBookmark bkg ON bkg.wAgentCodeIn = iou.wAgentCodeIn AND bkg.wType = 'AGENT' AND bkg.wActive = 'A' AND bkg.wBookmarkTeam = 'G'
    LEFT JOIN
    	cteContact c ON c.wAgentCodeIn = iou.wAgentCodeIn
    LEFT JOIN
    	#sResult_Penalty ioup ON iou.wAgentCodeIn = ioup.wAgentCodeIn
    LEFT JOIN
    	cteAgentBal ab ON ab.wAgentCodeIn = iou.wAgentCodeIn
	LEFT JOIN
		cteAgentFreeze af ON af.wAgentCodeIn = iou.wAgentCodeIn 
	LEFT JOIN
		cteAgentIsFreezed aif ON aif.wAgentCodeIn = iou.wAgentCodeIn 
	LEFT JOIN 
		mLookUp ml ON iou.wSite = ml.wCode AND ml.wType IN ('IOUSITE','F_GAMESITE')
	LEFT JOIN 
		cteCreditMarker cm ON iou.wAgentCodeIn  = cm.wAgentCodeIn
	LEFT JOIN 
		#sTmpLstFirstCreditMarkerExpireAgent cma ON iou.wAgentCodeIn = cma.wAgentCodeIn
	LEFT JOIN 
		cteAssessRemark crAssess on crAssess.wAgentCodeIn =a.wAgentCodeIn
	LEFT JOIN 
		ctePenaltyProblemRemark crPenaltyRemark on crPenaltyRemark.wAgentCodeIn =a.wAgentCodeIn
	LEFT JOIN
		cteTmpCreditRemark crTmpCreditRemark on crTmpCreditRemark.wAgentCodeIn =a.wAgentCodeIn
	LEFT JOIN 
		cteDayPassedWithFreeze cdwf ON cdwf.wAgentCodeIn = iou.wAgentCodeIn
    WHERE			
	---- Filter Label
		--(wLabelCount = (SELECT COUNT(*) FROM dbo.fnSplit(@pLabel,',')) OR ISNULL(@pLabel,'') = '')
		--AND 
		(ISNULL(@pContactMethordType,'') = '' OR c.wType = @pContactMethordType)
		AND 
			(ISNULL(@pResponseStatus,'') = '' OR c.wResponseStatus = @pResponseStatus)
		AND	
			((ISNULL(@pHaveStoreNoInt,'N') = 'N' OR ISNULL(@pHaveStoreNoInt,'N') = '') OR a.wStoreNoInt = 'Y')
		AND 
			((ISNULL(@pNonNotice,'N') = 'N' OR ISNULL(@pNonNotice,'N') = '') OR c.wAgentCodeIn IS NULL)
		AND 
			((ISNULL(@pSmallAmount,'N') = 'N' OR ISNULL(@pSmallAmount,'N') = '') OR ae.wSmallAmount = 'Y')
		AND	
			((ISNULL(@pCreditFull,'N') = 'N' OR ISNULL(@pCreditFull,'N') = '') OR cm.wAgentCodeIn IS NOT NULL)
		AND 
			((ISNULL(@pFirstCreditMarkerExpire,'N') = 'N' OR ISNULL(@pFirstCreditMarkerExpire,'N') = '')  OR cma.wAgentCodeIn IS NOT NULL)
		AND 
			(@pHoldComm = 'N' OR (@pHoldComm = 'Y' AND iou.wIsHoldComm = @pHoldComm))
		AND	
		(@pDayMissingContactFm = 0 OR (@pDayMissingContactFm >= (DATEDIFF(DAY,c.wCannotContactDate,@sNow)) AND (@pDayMissingContactTo <= (DATEDIFF(DAY,c.wCannotContactDate,@sNow)))))
	AND
		((ISNULL(@pSuccessFm,-1) <= ISNULL(wSuccessCount,0) AND ISNULL(@pSuccessTo,-1) >= ISNULL(wSuccessCount,0)) OR (ISNULL(@pSuccessFm,-1) = -1 AND ISNULL(@pSuccessTo,-1) = -1))	
	ORDER BY
    	CASE WHEN 
		   DATEDIFF(DAY,@sNow, c.wFirstActiveFollowDt) > 0
		OR DATEDIFF(DAY,@sNow, c.wFirstActiveAppointmentDt) > 0
		OR DATEDIFF(DAY,@sNow, c.wFirstActiveSolutionExpDt) > 0
		THEN 'T' ELSE 'A' END
		--wAgentCode_Display 
	------------------------------------------- Final Filter ---------------------------------------------------
	;with cteLabel as (
		Select  
			lbl.wAgentCodeIn
		from 
			#sLabel lbl
		inner join 
			dbo.fnSplit(ISNULL(@pLabel,''),',') p on p.item=lbl.wLabel
	)	
	SELECT 
		rtn.wAgentSort ,
        rtn.wSort1 ,
        rtn.wUpAgentLstOverDueDay ,
        rtn.wAgentCodeIn ,
        rtn.wAmountHKD ,
        CASE WHEN @pWithoutFreezeAmt = 'Y' AND @pShowSubsidiary = 'D' THEN rtn.wStdOutstandingExpire - rtn.wIsFreezedAmtHKD ELSE rtn.wStdOutstandingExpire END AS wStdOutstandingExpire ,
        rtn.wStdNonOutstandingExpire ,
        rtn.wOperationOutstandingExpire ,
        rtn.wOperationNonOutstandingExpire ,
        rtn.wForeignnOutstandingExpire ,
        rtn.wForeignNonOutstandingExpire ,
        rtn.wForeignDetailOutstandingExpire ,
        rtn.wForeignDetailOutstandingNonExpire ,
        rtn.wTotCreditAmt ,
        rtn.wIsFreezedAmtHKD ,
        rtn.wFreezeStoreAmtHKD ,
        rtn.wFreezeStoreAmtLineHKD ,
        rtn.wPenalty ,
        rtn.wPenaltyHKD ,
        rtn.wAgentCode ,
        rtn.wAgentCName ,
        rtn.wAgentCode_Display ,
        rtn.wUpAgentCodeIn ,
        rtn.wUpAgentCode ,
        rtn.wUpAgentCName ,
        rtn.wUpAgentCode_Display ,
        rtn.wGrpAgentCodeIn ,
        rtn.wGrpAgentCode ,
        rtn.wGrpAgentCName ,
        rtn.wGrpAgentCode_Display ,
        rtn.wCreateDate ,
        rtn.wResponse ,
        rtn.wRemark ,
        rtn.wPaymentMethod ,
        rtn.wPaymentRemark ,
        rtn.wRemind ,
        rtn.wStatus ,
        rtn.wDelayCount ,
        rtn.wLstIOUDateTime ,
        rtn.wLstOverDueDay ,
        rtn.wFollowDate ,
        rtn.wSite ,
        rtn.wIsBookmark ,
        rtn.wIsAttention ,
        rtn.wIsGroup ,
        rtn.wAppointmentCount ,
        rtn.wFailCount ,
        rtn.wDisConnectCount ,
        rtn.wDayPassed ,
        rtn.wLastSettleDay ,
        rtn.wOverdueHKD ,
        rtn.wFirstAppointmentDt ,
        rtn.wFirstFollowDt ,
        rtn.wFirstSolutionExpDt ,
        rtn.wHoldCommCount ,
        rtn.wOverdueOrderPc ,
        rtn.wOverdueAmtPc ,
        rtn.wCreditExpDay ,
        rtn.wAppointmentStatus ,
        rtn.wHasPlan ,
        rtn.wAssessRemark ,
        rtn.wPenaltyProblemRemark ,
        rtn.wTmpCreditRemark	 							
	FROM 
    	#RtnTable rtn
	LEFT JOIN dbo.mAgent a ON a.wAgentCodeIn = rtn.wAgentCodeIn
	WHERE 
		-- Bookmark
		(ISNULL(@pIsBookmark,'N') = 'N' OR ISNULL(@pIsBookmark,'N') = wIsBookmark)

	AND	-- Attention
		(ISNULL(@pAttention,'N') = 'N' OR ISNULL(@pAttention,'N') = rtn.wIsAttention)

	AND	-- 群組
		(ISNULL(@pGroup,'N') = 'N' OR ISNULL(@pGroup,'N') = rtn.wIsGroup)

	AND -- 不逹標次數
		((ISNULL(@pFailFm,-1) <= ISNULL(wFailCount,0) AND ISNULL(@pFailTo,-1) >= ISNULL(wFailCount,0)) OR (ISNULL(@pFailFm,-1) = -1 AND ISNULL(@pFailTo,-1) = -1))
		
	AND -- 失聯次數
		((ISNULL(@pDisConnectFm,-1) <= ISNULL(wDisConnectCount,0) AND ISNULL(@pDisConnectTo,-1) >= ISNULL(wDisConnectCount,0)) OR (ISNULL(@pDisConnectFm,-1) = -1 AND ISNULL(@pDisConnectTo,-1) = -1))		
		
	AND -- 約見次數
		((ISNULL(@pAppointmentFm,-1) <= ISNULL(wAppointmentCount,0) AND ISNULL(@pAppointmentTo,-1) >= ISNULL(wAppointmentCount,0)) OR (ISNULL(@pAppointmentFm,-1) = -1 AND ISNULL(@pAppointmentTo,-1) = -1))	
		
	AND -- 過期天數
		((ISNULL(@pDayPassedFm,0) <= wDayPassed AND ISNULL(@pDayPassedTo,0) >= wDayPassed) OR (ISNULL(@pDayPassedFm,0) = 0 AND ISNULL(@pDayPassedTo,0) = 0))

	AND -- 無還款天數 
		((ISNULL(@pNoReturnFm,0) <= ISNULL(wLastSettleDay,wDayPassed) AND ISNULL(@pNoReturnTo,0) >= ISNULL(wLastSettleDay,wDayPassed)) 
			OR (ISNULL(@pNoReturnFm,0) = 0 AND ISNULL(@pNoReturnTo,0) = 0))
					
	AND -- 倘欠利息
		((ISNULL(@pOutStandingPenaltyFm,0) <= ISNULL(wPenalty,0) AND ISNULL(@pOutStandingPenaltyTo,0) >= ISNULL(wPenalty,0)) OR (ISNULL(@pOutStandingPenaltyFm,0) = 0 AND ISNULL(@pOutStandingPenaltyTo,0) = 0))
				
	AND -- 過期數
		(((ISNULL(@pOverdueFm,0) <= ISNULL(wOverdueHKD,0) AND ISNULL(@pOverdueTo,0) >= ISNULL(wOverdueHKD,0)) OR (ISNULL(@pOverdueFm,0) = 0 AND ISNULL(@pOverdueTo,0) = 0)))
	
	AND -- 約見日期
		((@pAppointmentDateFm <= wFirstAppointmentDt AND @pAppointmentDateTo >= wFirstAppointmentDt) OR (@pAppointmentDateFm is null AND @pAppointmentDateTo is null))
	
	AND -- 跟進日期
		((@pFollowDateFm <= wFirstFollowDt AND @pFollowDateTo >= wFirstFollowDt) OR (@pFollowDateFm is null AND @pFollowDateTo is null))
	
	AND -- 方案到期日
		((@pSolutionExpDateFm <= wFirstSolutionExpDt AND @pSolutionExpDateTo >= wFirstSolutionExpDt) OR (@pSolutionExpDateFm is null AND @pSolutionExpDateTo is null))

	AND -- 不顯示HOLD 佣
		(@pNotShowHoldComm = 'N' OR wHoldCommCount = 0)

	AND -- 過期單比例
		(@pOverdueOrderPc = 0 OR wOverdueOrderPc >= @pOverdueOrderPc )

	AND -- 過期數比例
		(@pOverdueAmtPc = 0 OR wOverdueAmtPc >= @pOverdueAmtPc )

	AND -- 批額過期日數	(預算幾多天內批額會過期)
		(@pCreditExpDay	= 0 OR (wCreditExpDay > 0 AND @pCreditExpDay >= wCreditExpDay))
	AND -- 約見狀態
		(ISNULL(@pAppointmentStatus,'') = '' OR ISNULL(@pAppointmentStatus,'') = wAppointmentStatus)
	AND -- 有冇方案
		(ISNULL(@sCheckPlan,'A') = 'A' OR (ISNULL(@sCheckPlan,'A') = wHasPlan))
	AND -- 只有利息戶口顯示
		((@pInterestOnly = 'Y' AND rtn.wAmountHKD = 0 AND rtn.wPenaltyHKD > 0) 
		OR
		(@pInterestOnly <> 'Y' AND rtn.wAmountHKD > 0 AND rtn.wPenaltyHKD >= 0))
	AND -- Label Filter
		(@pLabel='' OR exists (Select wAgentCodeIn from cteLabel where wAgentCodeIN=rtn.wAgentCodeIn) )
	AND (@pLineGrp = '' OR @pLineGrp IN (a.wLineGrp,a.wViewGrp)) --2017-05-05 加上wLineGrp處理
	ORDER BY 
		wGrpAgentCodeIn,
		wUpAgentCodeIn, 
		wAgentCodeIn

	--SELECT * FROM #RtnTable WHERE #RtnTable.wUpAgentCodeIn = '1000010053'


	IF OBJECT_ID('tempdb..#sResult_IOU') IS NOT NULL
		DROP TABLE #sResult_IOU

	IF OBJECT_ID('tempdb..#sAgentFilter') IS NOT NULL
		DROP TABLE #sAgentFilter

	IF OBJECT_ID('tempdb..#sAgentGrouping') IS NOT NULL
		DROP TABLE #sAgentGrouping

	IF OBJECT_ID('tempdb..#sLabel') IS NOT NULL
		DROP TABLE #sLabel
	IF OBJECT_ID('tempdb..#RtnTable') IS NOT NULL
		DROP TABLE #RtnTable
	IF OBJECT_ID('tempdb..#sCurrRate') IS NOT NULL
		DROP TABLE #sCurrRate
	
	IF OBJECT_ID('tempdb..#sResult_Penalty') IS NOT NULL
		DROP TABLE #sResult_Penalty
	
END
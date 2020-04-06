SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCreditControlAgentListByFilterSet]
(
	@pAgentCodeIn		VARCHAR(14),  
	@pShowSubsidiary	CHAR(1) = 'N', -- N = 單一 / Y = 包括下線 (顯示下線名) / D = 直接信貸 (單一 但數字包括下線)
	@pLineGrp           NVARCHAR(10)   --2017-05-19 R#30577 加上wLineGrp處理	
	/*
		版面:信貸-->集團信貸Lst
		exec [spq].[GetCreditControlAgentListByFilterSet] '', 'N', N''
		exec [spq].[GetCreditControlAgentListByFilterSet] '', 'Y', N''
		exec [spq].[GetCreditControlAgentListByFilterSet] '', 'D', N''
	*/
)
AS
BEGIN
	SET NOCOUNT ON
	
	----------------------------------------------------------------------------
	-- For DBML get result set
	----------------------------------------------------------------------------
	/*
	DECLARE @sRtnTable TABLE(
		wAgentCName NVARCHAR(50),
		wAgentCode_Display NVARCHAR(60),
		wAgentCode NVARCHAR(20),
		wLineGrp NVARCHAR(10),
		wIntroducerCredit NVARCHAR(40),
		wOutsideCreditRemark NVARCHAR(200),
		wAgentCodeIn VARCHAR(14),
		wAmountHKD NUMERIC(18, 4),
		wOverdueHKD NUMERIC(18, 4),
		wAlmostDueHKD NUMERIC(18, 4),
		wActualOverdueAmtHKD NUMERIC(18, 4),
		wDayPassed INT,
		wBookmarkTeam CHAR(1),
		wOverdueAmtPc NUMERIC(12, 6),
		wOverdueOrderPc NUMERIC(12, 6),
		wLatestContactDT DATETIME2(7),
		wLatestReminderDt DATETIME2(7),
		wLastSolutionExpDate DATE,
		wFirstFollowDt DATETIME2(7),
		wFirstAppointmentDt DATETIME2(7),
		wFirstSolutionExpDt DATE,
		wPenalty NUMERIC(18, 4),
		wPenaltyHKD NUMERIC(18, 4),
		wCredit NUMERIC(18, 4),
		wCapitalAmt NUMERIC(18, 4),
		wCreditAmt NUMERIC(18, 4),
		wMthInterestAmt NUMERIC(18, 4),
		wCreditCapitalAmt NUMERIC(18, 4),
		wMasterCasinoCreditAmt NUMERIC(18, 4),
		wHoldChipAmtHKD NUMERIC(18, 4),
		wIsFreezedAmtHKD NUMERIC(18, 4),
		wFreezeStoreAmtHKD NUMERIC(18, 4),
		wFreezeStoreAmtLineHKD NUMERIC(18, 4),
		wTtlStoreHKD NUMERIC(18, 4),
		wCreditExpDay INT,
		wLastSettleDay INT,
		wIOUCount INT,
		wOverdueCount INT,
		wBadDebtCount INT,
		wTotPhoneContactCount INT,
		wPhoneContactCount_Success INT,
		wPhoneContactCount_Fail INT,
		wCannotContactDate DATE,
		wLastAppointmentDate DATE,
		wFirstActiveSolutionExpDt DATE,
		wAppointmentCount INT,
		wFailCount INT,
		wDisConnectCount INT,
		wHoldCommCount INT,
		wIsBlackList CHAR(1),
		wIsBookmark VARCHAR(1),
		wIsComing VARCHAR(1),
		wIsAppointmentExpire VARCHAR(1),
		wIsFollow VARCHAR(1),
		wIsSolutionExpire VARCHAR(1),
		wIsExprie VARCHAR(1),
		wStatus VARCHAR(1),
		wAppointmentStatus VARCHAR(10),
		wHasPlan CHAR(1),
		wExpireCreditDate DATE,
		wCategoryLable VARCHAR(50),
		wFilterGrp_DAY_CName NVARCHAR(50),
		wFilterGrp_DAY_EName VARCHAR(100),
		wFilterGrp_DAY INT,
		wFilterGrp_AMOUNT_CName NVARCHAR(50),
		wFilterGrp_AMOUNT_EName VARCHAR(100),
		wFilterGrp_AMOUNT INT,
		wFilterGrp_CATEGORY_CName NVARCHAR(50),
		wFilterGrp_CATEGORY_EName VARCHAR(100),
		wFilterGrp_CATEGORY INT
		)

	SELECT * FROM @sRtnTable srt 

	--*/
	----------------------------------------------------------------------------
	-- All Result set
	----------------------------------------------------------------------------
	CREATE TABLE #RtnTable (
		wAgentCName NVARCHAR(50),
		wAgentCode_Display NVARCHAR(60),
		wAgentCode NVARCHAR(20),
		wLineGrp NVARCHAR(10),
		wIntroducerCredit NVARCHAR(40),
		wOutsideCreditRemark NVARCHAR(200),
		wAgentCodeIn VARCHAR(14),
		wAmountHKD NUMERIC(18, 4),
		wOverdueHKD NUMERIC(18, 4),
		wAlmostDueHKD NUMERIC(18, 4),
		wActualOverdueAmtHKD NUMERIC(18, 4),
		wDayPassed INT,
		wBookmarkTeam CHAR(1),
		wOverdueAmtPc NUMERIC(12, 6),
		wOverdueOrderPc NUMERIC(12, 6),
		wLatestContactDT DATETIME2(7),
		wLatestReminderDt DATETIME2(7),
		wLastSolutionExpDate DATE,
		wFirstFollowDt DATETIME2(7),
		wFirstAppointmentDt DATETIME2(7),
		wFirstSolutionExpDt DATE,
		wPenalty NUMERIC(18, 4),
		wPenaltyHKD NUMERIC(18, 4),
		wCredit NUMERIC(18, 4),
		wCapitalAmt NUMERIC(18, 4),
		wCreditAmt NUMERIC(18, 4),
		wMthInterestAmt NUMERIC(18, 4),
		wCreditCapitalAmt NUMERIC(18, 4),
		wMasterCasinoCreditAmt NUMERIC(18, 4),
		wHoldChipAmtHKD NUMERIC(18, 4),
		wIsFreezedAmtHKD NUMERIC(18, 4),
		wFreezeStoreAmtHKD NUMERIC(18, 4),
		wFreezeStoreAmtLineHKD NUMERIC(18, 4),
		wTtlStoreHKD NUMERIC(18, 4),
		wCreditExpDay INT,
		wLastSettleDay INT,
		wIOUCount INT,
		wOverdueCount INT,
		wBadDebtCount INT,
		wTotPhoneContactCount INT,
		wPhoneContactCount_Success INT,
		wPhoneContactCount_Fail INT,
		wCannotContactDate DATE,
		wLastAppointmentDate DATE,
		wFirstActiveSolutionExpDt DATE,
		wAppointmentCount INT,
		wFailCount INT,
		wDisConnectCount INT,
		wHoldCommCount INT,
		wIsBlackList CHAR(1),
		wIsBookmark VARCHAR(1),
		wIsComing VARCHAR(1),
		wIsAppointmentExpire VARCHAR(1),
		wIsFollow VARCHAR(1),
		wIsSolutionExpire VARCHAR(1),
		wIsExprie VARCHAR(1),
		wStatus VARCHAR(1),
		wAppointmentStatus VARCHAR(10),
		wHasPlan CHAR(1),
		wExpireCreditDate DATE,
		wCategoryLable VARCHAR(50),
		wFilterGrp_DAY_CName NVARCHAR(50),
		wFilterGrp_DAY_EName VARCHAR(100),
		wFilterGrp_DAY INT,
		wFilterGrp_AMOUNT_CName NVARCHAR(50),
		wFilterGrp_AMOUNT_EName VARCHAR(100),
		wFilterGrp_AMOUNT INT,
		wFilterGrp_CATEGORY_CName NVARCHAR(50),
		wFilterGrp_CATEGORY_EName VARCHAR(100),
		wFilterGrp_CATEGORY INT
		)

	----------------------------------------------------------------------------
	-- Local variable
	----------------------------------------------------------------------------
	DECLARE @sNow DATETIME2

	SET @sNow = dbo.fnUTC8Now()

	SELECT wCurr AS wCurrCode,
		wToCurr AS wToCurrCode,
		wFxRate,
		'D' AS wRateType
	INTO #sCurrRate
	FROM dbo.fnGetCurrListByDate('', 'HKD', dbo.fnUTC8Now())

	----------------------------------------------------------------------------
	CREATE TABLE #sLabel (
		wAgentCodeIn VARCHAR(14),
		wLabel VARCHAR(20),
		wSeq INT,
		wColorA VARCHAR(20),
		wColorB VARCHAR(20),
		wTitle NVARCHAR(100),
		wTextColor VARCHAR(20)
		-- wRemark  NVARCHAR(2000) fix bug 20180504  --2018-02-06 OP#15282 查數易 [消費特批] 顯示備注,改了spq.GetAgentLabel 的返回值,所以相關的調用都加上wRemark 
	)

	INSERT INTO #sLabel
	EXEC [spq].[GetAgentLabel] ''

	----------------------------------------------------------------------------
	-- Exclude LineGrp
	----------------------------------------------------------------------------
	DECLARE @sExcludeLineGrp AS TABLE (wLineGrp NVARCHAR(10) PRIMARY KEY)

	INSERT INTO @sExcludeLineGrp (wLineGrp)
	SELECT wLineGrp
	FROM mCompanyLineGrp clg
	WHERE wLineGrp != ''
		AND clg.wExpireYearMth = ''
		AND wHaveCounter = 1
	GROUP BY wLineGrp

	----------------------------------------------------------------------------
    -- For Agent Grouping & Agent Scope
    ----------------------------------------------------------------------------
    CREATE TABLE #sAgentGrouping (
    	wAgentCodeIn		VARCHAR(14) NOT NULL,
        wLvlAgentCodeIn		VARCHAR(14)	NOT NULL
        UNIQUE(wAgentCodeIn, wLvlAgentCodeIn)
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
	AND (@pLineGrp = '' OR @pLineGrp IN (a.wLineGrp,a.wViewGrp)) --2017-05-19 R#30577 加上wLineGrp處理	
    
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
 --   SELECT * FROM #sAgentGrouping
	--SELECT COUNT(*) FROM #sAgentGrouping

    TRUNCATE TABLE #sAgentFilter
   	INSERT #sAgentFilter (wAgentCodeIn)
    SELECT wAgentCodeIn FROM #sAgentGrouping GROUP BY wAgentCodeIn ORDER BY wAgentCodeIn
    
	----------------------------------------------------------------------------
	CREATE TABLE #sResult_IOU (
		wAgentCodeIn VARCHAR(14),
		wAmountHKD NUMERIC(18, 4),
		wOverdueHKD NUMERIC(18, 4),
		wAlmostDueHKD NUMERIC(18, 4),
		wFreezeAmtHKD NUMERIC(18, 4),
		wActualOverdueAmtHKD NUMERIC(18, 4) DEFAULT 0,
		wDayPassed INT,
		wIOUCount INT,
		wOverdueCount INT,
		wBadDebtCount INT,
		wIsDisplay CHAR(1) NOT NULL DEFAULT 'N' UNIQUE (wAgentCodeIn)
		)

	CREATE CLUSTERED INDEX idx_tmp_sResult_IOU ON #sResult_IOU (wAgentCodeIn)

	CREATE TABLE #sResult_Penalty (
		wAgentCodeIn VARCHAR(14),
		wIOUPenalty NUMERIC(18, 4),
		wIOUPenaltyHKD NUMERIC(18, 4) UNIQUE (wAgentCodeIn)
		)

	CREATE CLUSTERED INDEX idx_tmp_sResult_Penalty ON #sResult_Penalty (wAgentCodeIn)

	----------------------------------------------------------------------------
	-- Insert #sResult_IOU
	;WITH cteIOUALL
	AS (
		SELECT wAgentCodeIn = fil.wLvlAgentCodeIn,
			wAmountHKD = SUM(miou.wOutstanding * scr.wFxRate),
			wOverdueHKD = SUM(CASE WHEN miou.wOverdue = 'Y' THEN miou.wOutstanding * scr.wFxRate ELSE 0 END),
			wAlmostDueHKD = SUM(CASE WHEN DATEDIFF(DAY, ISNULL(miou.wCheckOutDateTime, miou.wCurDateTime), CAST(@sNow AS DATE)) + 1 >= ISNULL(miou.wCreditDay, 0) - 2
						AND DATEDIFF(DAY, ISNULL(miou.wCheckOutDateTime, miou.wCurDateTime), CAST(@sNow AS DATE)) + 1 <= ISNULL(miou.wCreditDay, 0) THEN (miou.wAmount - miou.wTotSetAmt) * scr.wFxRate ELSE 0 END),
			wFreezeAmtHKD = SUM(miou.wFreezeAmt * scr.wFxRate),
			wDayPassed = MAX(CASE WHEN miou.wMType IN ('Y', 'F') THEN DATEDIFF(DAY, ISNULL(miou.wCheckOutDateTime, miou.wCurDateTime), @sNow) - ISNULL(miou.wCreditDay, 0) + 1 ELSE DATEDIFF(DAY, miou.wCurDateTime, @sNow) - ISNULL(miou.wCreditDay, 0) + 1 END),
			wIOUCount = COUNT(*),
			wOverdueCount = COUNT(CASE WHEN miou.wOverdue = 'Y' THEN 1 ELSE NULL END),
			wBadDebtCount = COUNT(CASE WHEN miou.wBadDebt = 'Y' THEN 1 ELSE NULL END)
		FROM mAgentIOU miou
		INNER JOIN #sAgentGrouping fil
			ON miou.wAgentCodeIn = fil.wAgentCodeIn
		LEFT JOIN #sCurrRate scr
			ON miou.wCurrCode = scr.wCurrCode
		WHERE (miou.wCheckOutDateTime IS NOT NULL)
			--AND (ISNULL(miou.wBadDebt, 'N') = 'N') 
		GROUP BY fil.wLvlAgentCodeIn
		)
	INSERT INTO #sResult_IOU (
		wAgentCodeIn,
		wAmountHKD,
		wOverdueHKD,
		wAlmostDueHKD,
		wFreezeAmtHKD,
		wActualOverdueAmtHKD,
		wDayPassed,
		wIOUCount,
		wOverdueCount,
		wBadDebtCount,
		wIsDisplay
		)
	SELECT iou.wAgentCodeIn,
		wAmountHKD = SUM(wAmountHKD),
		wOverdueHKD = SUM(wOverdueHKD),
		wAlmostDueHKD = SUM(wAlmostDueHKD),
		wFreezeAmtHKD = SUM(wFreezeAmtHKD),
		wActualOverdueAmtHKD = SUM(wOverdueHKD - wFreezeAmtHKD),
		wDayPassed = MAX(wDayPassed),
		wIOUCount = SUM(wIOUCount),
		wOverdueCount = SUM(wOverdueCount),
		wBadDebtCount = SUM(wBadDebtCount),
		wIsDisplay = 'Y'
	FROM cteIOUALL iou
	GROUP BY iou.wAgentCodeIn
	ORDER BY iou.wAgentCodeIn

	----------------------------------------------------------------------------
    -- for filter out agent for display, example, agent has no outstanding nor almost ourstanding
    ----------------------------------------------------------------------------
	/*
	;WITH cteAgent AS (
		SELECT fil.wAgentCodeIn,
			fil.wLvlAgentCodeIn
		FROM mAgentIOU miou
		INNER JOIN #sAgentGrouping fil
			ON miou.wAgentCodeIn = fil.wAgentCodeIn
		WHERE (miou.wCheckOutDateTime IS NOT NULL)
			AND (
				miou.wOverdue = 'Y'
				OR (
					DATEDIFF(DAY, ISNULL(miou.wCheckOutDateTime, miou.wCurDateTime), CAST(@sNow AS DATE)) + 1 >= ISNULL(miou.wCreditDay, 0) - 2
					AND DATEDIFF(DAY, ISNULL(miou.wCheckOutDateTime, miou.wCurDateTime), CAST(@sNow AS DATE)) + 1 <= ISNULL(miou.wCreditDay, 0)
					)
				)
			AND (
				miou.wBadDebt = 'N'
				)		 
		GROUP BY fil.wAgentCodeIn,
			fil.wLvlAgentCodeIn

	)

	DELETE iou FROM #sResult_IOU iou LEFT JOIN cteAgent a ON iou.wAgentCodeIn = a.wAgentCodeIn OR iou.wAgentCodeIn = a.wLvlAgentCodeIn WHERE a.wAgentCodeIn IS NULL AND a.wLvlAgentCodeIn IS NULL
	*/
	----------------------------------------------------------------------------
    -- END filter out agent
    ----------------------------------------------------------------------------
	
	;WITH cteAllIOUPenalty AS 
	(
	   SELECT RowID, wCurPenalty, wTotSettleAmt, wCurPenaltyHKD, wTotSettleAmtHKD, wAgentCodeIn, wActionType, wDisable_Current, 
	   wDisable_Permanent, wStatus
	   FROM dbo.eIOUPenalty AS eip WITH (NOLOCK)
	--    UNION ALL
	--    SELECT RowID, wCurPenalty, wTotSettleAmt, wCurPenaltyHKD, wTotSettleAmtHKD, wAgentCodeIn, wActionType, wDisable_Current, 
	--    wDisable_Permanent, wStatus 
	--    FROM arch.vwIOUPenalty AS vip WITH (NOLOCK)
     ),
	cteIOUPenaltyALL AS (
		SELECT 
        	wAgentCodeIn = fil.wLvlAgentCodeIn,
			wIOUPenalty = SUM(ISNULL(ip.wCurPenalty,0)- ISNULL(ip.wTotSettleAmt,0)),
			wIOUPenaltyHKD = SUM(ISNULL(ip.wCurPenaltyHKD,0)- ISNULL(ip.wTotSettleAmtHKD,0))
		FROM 
        	cteAllIOUPenalty ip 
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
	/*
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
	          wAmountHKD ,
	          wOverdueHKD ,
	          wAlmostDueHKD,
			  wFreezeAmtHKD,
              wActualOverdueAmtHKD,
	          wDayPassed ,
	          wIOUCount ,
	          wOverdueCount,
              wIsDisplay
	        )
	SELECT 
		wAgentCodeIn = ioup.wAgentCodeIn,
	    wAmountHKD		= 0,
	    wOverdueHKD		= 0,
	    wAlmostDueHKD	= 0,
		wFreezeAmtHKD	= 0,
        wActualOverdueAmtHKD = 0,
	    wDayPassed		= 0,
	    wIOUCount		= 0,
	    wOverdueCount	= 0,
        'Y'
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
		) ioup
	LEFT JOIN 
		#sResult_IOU iou 
	ON 
		ioup.wAgentCodeIn = iou.wAgentCodeIn 
	WHERE 
		iou.wAgentCodeIn IS NULL
	AND
		ioup.wIOUPenaltyHKD > 0   
	*/
	---------------------------------------------------------------------------------
	-- 轉換LABEL 用作 FILTER
	;WITH cteAllCreditControlContactDtl AS (
		SELECT wContactRID, wSeqNo, wLabel, wRefNo, wCount, wUpdDt FROM dbo.eCreditControlContactDtl AS ecccd WITH (nolock)
		UNION ALL
		SELECT wContactRID, wSeqNo, wLabel, wRefNo, wCount, wUpdDt FROM arch.vwCreditControlContactDtl AS vcccd WITH (nolock)
	), cteAllCreditTran AS (
		SELECT RowID, wAgentCodeIn, wCapitalAmt, wCreditAmt, wMthInterestAmt, wCreditCapitalAmt, wMasterCasinoCreditAmt,
		wCreditDay, wCreateDate, wCurrCode, wStatus, wCurDateTime, wCreditAmtDiff, wCreditCapitalAmtDiff, wURemarkDiff,
		wCreditAmtYellowDiff, wCreditYellow_TypeDiff, wCreditAmtForeignDiff, wCreditForeign_TypeDiff, wMasterCasinoCreditAmtDiff,
		wCashLoanAmtDiff, wCreditExpiryDate
		FROM dbo.eCreditTran AS ect WITH (nolock)
		UNION ALL
		SELECT RowID, wAgentCodeIn, wCapitalAmt, wCreditAmt, wMthInterestAmt, wCreditCapitalAmt, wMasterCasinoCreditAmt,
		wCreditDay, wCreateDate, wCurrCode, wStatus, wCurDateTime, wCreditAmtDiff, wCreditCapitalAmtDiff, wURemarkDiff,
		wCreditAmtYellowDiff, wCreditYellow_TypeDiff, wCreditAmtForeignDiff, wCreditForeign_TypeDiff, wMasterCasinoCreditAmtDiff,
		wCashLoanAmtDiff, wCreditExpiryDate 
		FROM arch.vwCreditTran AS vct WITH (nolock)
	),  cteContactDtl
	AS (
		SELECT dtla.wRefNo,
			wFailCount = SUM(CASE WHEN dtla.wLabel = 'FAILSOLUTION' THEN wCount ELSE 0 END),
			wDisConnectCount = SUM(CASE WHEN dtla.wLabel = 'DISCONNECT' THEN wCount ELSE 0 END)
		FROM cteAllCreditControlContactDtl dtla
		INNER JOIN (
			SELECT wLabel,
				wRefNo,
				MAX(wUpdDt) AS wUpdDt
			FROM cteAllCreditControlContactDtl
			GROUP BY wLabel,
				wRefNo
			) dtlb
			ON dtla.wLabel = dtlb.wLabel
				AND dtla.wRefNo = dtlb.wRefNo
				AND dtla.wUpdDt = dtlb.wUpdDt
		GROUP BY dtla.wRefNo
	), 
	cteAllCreditControlCase AS (
		SELECT RowID, wRefNo, wStatus FROM dbo.eCreditControlCase AS eccc WITH (nolock)
		-- UNION ALL
		-- SELECT RowID, wRefNo, wStatus FROM arch.vwCreditControlCase AS vccc WITH (nolock)
	), 
	cteAllCreditControlContact AS (
		SELECT RowID, wAgentCodeIn, wSeq, wFollowDateTime, wAppointmentDate, wSolutionExpDate, wRefNo, wStatus, wContactDate,
		wCurDateTime, wResponseStatus, wType, wCannotContactDate 
		FROM dbo.eCreditControlContact AS eccc WITH (nolock)
		UNION ALL
		SELECT RowID, wAgentCodeIn, wSeq, wFollowDateTime, wAppointmentDate, wSolutionExpDate, wRefNo, wStatus, wContactDate,
		wCurDateTime, wResponseStatus, wType, wCannotContactDate   
		FROM arch.vwCreditControlContact AS vccc WITH (nolock)
		),
	cteLastContact
	AS (
		SELECT ccc.wAgentCodeIn,
			wSeq = MAX(ccc.wSeq),
			--wLatestContactDT = MAX(ccc.wContactDate), 
			wLatestReminderDt = MAX(ccc.wFollowDateTime),
			-- 拎最近一次
			wFirstFollowDt = MIN(CASE WHEN DATEDIFF(DAY, @sNow, ccc.wFollowDateTime) >= 0 THEN ccc.wFollowDateTime ELSE NULL END),
			wFirstAppointmentDt = MIN(CASE WHEN DATEDIFF(DAY, @sNow, ccc.wAppointmentDate) >= 0 THEN ccc.wAppointmentDate ELSE NULL END),
			wFirstSolutionExpDt = MIN(CASE WHEN DATEDIFF(DAY, @sNow, ccc.wSolutionExpDate) >= 0 THEN ccc.wSolutionExpDate ELSE NULL END),
			-- 拎大過今日最近一次
			wFirstActiveFollowDt = MIN(CASE WHEN DATEDIFF(DAY, @sNow, ccc.wFollowDateTime) > 0 THEN ccc.wFollowDateTime ELSE NULL END),
			wFirstActiveAppointmentDt = MIN(CASE WHEN DATEDIFF(DAY, @sNow, ccc.wAppointmentDate) > 0 THEN ccc.wAppointmentDate ELSE NULL END),
			wFirstActiveSolutionExpDt = MIN(CASE WHEN DATEDIFF(DAY, @sNow, ccc.wSolutionExpDate) > 0 THEN ccc.wSolutionExpDate ELSE NULL END)
		FROM cteAllCreditControlContact ccc
		INNER JOIN cteAllCreditControlCase cCase
			ON ccc.wRefNo = cCase.wRefNo
		WHERE ccc.wStatus = 'A'
			AND cCase.wStatus = 'A'
		GROUP BY ccc.wAgentCodeIn
		),
	cteLastContactDT
	AS (
		SELECT cc.*,
			wLatestContactDT = ccc.wContactDate,
			wLastSolutionExpDate = ccc.wSolutionExpDate
		FROM cteLastContact cc
		INNER JOIN cteAllCreditControlContact ccc
			ON ccc.wAgentCodeIn = cc.wAgentCodeIn
				AND ccc.wSeq = cc.wSeq
		),
	cteContact
	AS (
		SELECT ccc.wAgentCodeIn,
			cc.wLatestContactDT,
			cc.wLatestReminderDt,
			cc.wLastSolutionExpDate,
			wFirstFollowDt,
			wFirstAppointmentDt,
			wFirstSolutionExpDt,
			wFirstActiveFollowDt,
			wFirstActiveAppointmentDt,
			wFirstActiveSolutionExpDt,
			wTotPhoneContactCount = (
				SELECT COUNT(1)
				FROM cteAllCreditControlContact Subccc
				WHERE Subccc.wRefNo = ccc.wRefNo
					AND Subccc.wCurDateTime <= @sNow
					AND Subccc.wType = 'PHONE'
					AND Subccc.wResponseStatus <> ''
					),
			wPhoneContactCount_Success = (
				SELECT COUNT(1)
				FROM cteAllCreditControlContact Subccc
				WHERE Subccc.wRefNo = ccc.wRefNo
					AND Subccc.wCurDateTime <= @sNow
					AND Subccc.wType = 'PHONE'
					AND Subccc.wResponseStatus IN ( 'ReceiveCall', 'OtherPplReceiveCall', 'TEXTREPLAY')
					AND Subccc.wResponseStatus <> ''
					),
			wPhoneContactCount_Fail = (
				SELECT COUNT(1)
				FROM cteAllCreditControlContact Subccc
				WHERE Subccc.wRefNo = ccc.wRefNo
					AND Subccc.wCurDateTime <= @sNow
					AND Subccc.wType = 'PHONE'
					AND Subccc.wResponseStatus NOT IN ( 'ReceiveCall', 'OtherPplReceiveCall', 'TEXTREPLAY')
					AND Subccc.wResponseStatus <> ''
					),
			wCannotContactDate = (
				SELECT MAX(Subccc.wCannotContactDate)
				FROM cteAllCreditControlContact Subccc
				WHERE Subccc.wRefNo = ccc.wRefNo
					AND wAppointmentDate <= @sNow
				),
			wLastAppointmentDate = (
				SELECT MAX(Subccc.wAppointmentDate)
				FROM cteAllCreditControlContact Subccc
				WHERE Subccc.wRefNo = ccc.wRefNo
					--AND wAppointmentDate <= @sNow
				),
			wAppointmentCount = (
				SELECT COUNT(1)
				FROM cteAllCreditControlContact Subccc
				WHERE Subccc.wRefNo = ccc.wRefNo
					--AND wAppointmentDate <= @sNow
				),
			wFailCount = dtl.wFailCount,
			wDisConnectCount = dtl.wDisConnectCount,
			wHoldCommCount = (
				SELECT COUNT(*)
				FROM cteAllCreditControlContactDtl cccd
				WHERE cccd.wContactRID = ccc.RowID
					AND cccd.wLabel = 'HOLDCOMM'
				),
			ccc.wAppointmentStatus,
			wHasPlan = CASE WHEN (LEN(ccc.wSolution) > 1 AND (
								SELECT COUNT(*)
								FROM #sLabel
								WHERE wAgentCodeIn = fil.wAgentCodeIn
									AND wLabel IN ('FAILSOLUTION', 'REALLOCATE', 'BLACKLIST')
								) = 0) THEN 'Y'
							WHEN (LEN(ccc.wSolution) > 1 AND (
								SELECT COUNT(*)
								FROM #sLabel
								WHERE wAgentCodeIn = fil.wAgentCodeIn
									AND wLabel IN ('FAILSOLUTION', 'REALLOCATE', 'BLACKLIST')
								) <> 0) THEN 'F' 
							ELSE 'N'
							END,
			wBlackList = (
				CASE WHEN (
							SELECT COUNT(*)
							FROM #sLabel
							WHERE wAgentCodeIn = fil.wAgentCodeIn
								AND wLabel IN ('BLACKLIST')
							) > 0 THEN 'Y' ELSE 'N' END
				)
		FROM eCreditControlContact(NOLOCK) ccc
		INNER JOIN #sAgentFilter fil
			ON ccc.wAgentCodeIn = fil.wAgentCodeIn
		INNER JOIN cteLastContactDT cc
			ON ccc.wAgentCodeIn = cc.wAgentCodeIn
				AND ccc.wSeq = cc.wSeq
		LEFT JOIN cteContactDtl dtl
			ON ccc.wRefNo = dtl.wRefNo
		),
	cteAgentBal
	AS (
		SELECT wAgentCodeIn = fil.wLvlAgentCodeIn,
			wHoldChipAmtHKD = SUM(ab.wHoldChipAmt * CASE WHEN ab.wCurrCode = 'HKD' THEN 1 ELSE scr.wFxRate END),
			wStoreCashChipHKD = SUM(ab.wStoreCashChip * CASE WHEN ab.wCurrCode = 'HKD' THEN 1 ELSE scr.wFxRate END),
			wStoreChipHKD = SUM(ab.wStoreChip * CASE WHEN ab.wCurrCode = 'HKD' THEN 1 ELSE scr.wFxRate END)
		FROM mAgentBal(NOLOCK) ab
		INNER JOIN #sAgentGrouping fil
			ON ab.wAgentCodeIn = fil.wAgentCodeIn
		LEFT JOIN #sCurrRate scr
			ON ab.wCurrCode = scr.wCurrCode
		GROUP BY fil.wLvlAgentCodeIn
		),
	cteCredit
	AS (
		SELECT ct.wAgentCodeIn,
			wCapitalAmt = SUM(ISNULL(wCapitalAmt, 0) * cur.wFxRate),
			wCreditAmt = SUM(ISNULL(wCreditAmt, 0) * cur.wFxRate),
			wMthInterestAmt = SUM(ISNULL(wMthInterestAmt, 0) * cur.wFxRate),
			wCreditCapitalAmt = SUM(ISNULL(wCreditCapitalAmt, 0) * cur.wFxRate),
			wMasterCasinoCreditAmt = SUM(ISNULL(wMasterCasinoCreditAmt, 0) * cur.wFxRate),
			wCreditExpDay = MAX(DATEDIFF(DAY, @sNow, DATEADD(DAY, ct.wCreditDay, ct.wCreateDate)))
		FROM cteAllCreditTran ct
		INNER JOIN #sAgentFilter fil
			ON ct.wAgentCodeIn = fil.wAgentCodeIn
		LEFT JOIN dbo.fnGetCurrList('', 'HKD', '', '', '') cur
			ON ct.wCurrCode = cur.wCurr
		WHERE ct.wStatus = 'O'
		GROUP BY ct.wAgentCodeIn
		),
	cteCommALL
	AS (
		SELECT wAgentCodeIn = fil.wLvlAgentCodeIn,
			wOutStandingCommAmt = SUM(ISNULL(wCommissionCutoff, 0) * cur.wFxRate)
		FROM eSettleTran(NOLOCK) st
		INNER JOIN #sAgentGrouping fil
			ON st.wAgentCodeIn = fil.wAgentCodeIn
		LEFT JOIN dbo.fnGetCurrList('', 'HKD', '', '', '') cur
			ON st.wCurrCode = cur.wCurr
		WHERE wStatus = 'O'
			AND wCurDateTime > DATEADD(MONTH, - 6, @sNow)
			AND ISNULL(wCommissionCutoff, 0) * cur.wFxRate > 0
		GROUP BY fil.wLvlAgentCodeIn
		),
	cteComm
	AS (
		SELECT TOP 1000000 wAgentCodeIn,
			wOutStandingCommAmt = SUM(wOutStandingCommAmt)
		FROM cteCommALL
		GROUP BY wAgentCodeIn
		ORDER BY wAgentCodeIn
		),
	cteAgentExt
	AS (
		SELECT TOP 1000000 ae.wAgentCodeIn,
			wOutsideCreditRemark,
			wIntroducerCredit,
			wUpdBy,
			wUpdDt,
			wStopM,
			wStopSettleTran,
			wCreditBlackList,
			wLastSettleDt,
			wLastOverdueSettleDt,
			DATEDIFF(DAY, wLastOverdueSettleDt, @sNow) AS wLastSettleDay
		FROM mAgentExt ae
		INNER JOIN #sAgentFilter fil
			ON ae.wAgentCodeIn = fil.wAgentCodeIn
		ORDER BY ae.wAgentCodeIn
		),
	cteAgentFreeze
	AS (
		-- 凍結借貸存款卡
		SELECT wAgentCodeIn = al.wLvlAgentCodeIn,
			wFreezeAmtHKD = SUM(CASE WHEN ab.wAgentCodeIn = al.wLvlAgentCodeIn THEN ab.wFreezeAmt * CASE WHEN ab.wCurrCode = 'HKD' THEN 1 ELSE scr.wFxRate END ELSE 0 END),
			wFreezeAmtLineHKD = SUM(ab.wFreezeAmt * CASE WHEN ab.wCurrCode = 'HKD' THEN 1 ELSE scr.wFxRate END)
		FROM dbo.mAgentBal ab
		INNER JOIN dbo.mAgentLevel al
			ON ab.wAgentCodeIn = al.wAgentCodeIn
		LEFT JOIN #sCurrRate scr
			ON ab.wCurrCode = scr.wCurrCode
		WHERE al.wLvlAgentCodeIn IN (
				SELECT wLvlAgentCodeIn
				FROM #sAgentGrouping
				GROUP BY wLvlAgentCodeIn
				)
			AND al.wExpireYearMth = ''
		GROUP BY al.wLvlAgentCodeIn
		), 
	cteAllCapitalTranFreezeDtl AS (
		SELECT RowID, wIOUAgentCodeIn, wFreezeAmt, wSettleAmt, wCurrCode FROM dbo.eCapitalTranFreezeDtl AS ectfd WITH (nolock)
		UNION ALL
		SELECT RowID, wIOUAgentCodeIn, wFreezeAmt, wSettleAmt, wCurrCode FROM arch.vwCapitalTranFreezeDtl AS vctfd WITH (nolock) 
	), 
	cteAgentIsFreezed
	AS (
		-- 被上線凍M 之金額
		SELECT wAgentCodeIn = wIOUAgentCodeIn,
			wIsFreezedAmtHKD = SUM(wFreezeAmt - wSettleAmt * scr.wFxRate)
		FROM cteAllCapitalTranFreezeDtl ectd
		LEFT JOIN #sCurrRate scr
			ON ectd.wCurrCode = scr.wCurrCode
		GROUP BY wIOUAgentCodeIn
		),
		--已過期批額
	cteAgentCreditDiff
	AS (
		--最後UPDATE 批額日期
		SELECT wAgentCodeIn,
			MAX(wCurDateTime) AS wCurDateTime
		FROM cteAllCreditTran
		WHERE wCreditAmtDiff != 0
			OR wCreditCapitalAmtDiff != 0
			OR ISNULL(wURemarkDiff, '') != ''
			OR wCreditAmtYellowDiff != 0
			OR ISNULL(wCreditYellow_TypeDiff, '') != ''
			OR wCreditAmtForeignDiff != 0
			OR ISNULL(wCreditForeign_TypeDiff, '') != ''
			OR wMasterCasinoCreditAmtDiff != 0
			OR wCashLoanAmtDiff != 0
		GROUP BY wAgentCodeIn
		),
	cteAgentCredit
	AS (
		--最新輸入批額日
		SELECT ec.wAgentCodeIn,
			MAX(ec.wCurDateTime) AS wCurDateTime
		FROM cteAllCreditTran ec
		INNER JOIN cteAgentCreditDiff ecd
			ON ec.wAgentCodeIn = ecd.wAgentCodeIn
		WHERE ec.wStatus = 'O'
		GROUP BY ec.wAgentCodeIn
		),
	cteAgentCreditDate
	AS (
		SELECT ec.wAgentCodeIn,
			ec.wCreditExpiryDate
		FROM cteAllCreditTran ec
		INNER JOIN cteAgentCredit ecc
			ON ecc.wAgentCodeIn = ec.wAgentCodeIn
				AND ecc.wCurDateTime = ec.wCurDateTime
		INNER JOIN cteAgentCreditDiff ecd
			ON ec.wAgentCodeIn = ecd.wAgentCodeIn
		INNER JOIN dbo.mAgent ma
			ON ma.wAgentCodeIn = ec.wAgentCodeIn
				AND ISNULL(ma.wIsDirectCreditAcc, 'N') = 'Y'
		),
	cteAllCreditControlBookmark AS (
		SELECT RowID, wType, wActive, wBookmarkTeam, wAgentCodeIn FROM dbo.eCreditControlBookmark AS ecb WITH (nolock)
		UNION ALL
		SELECT RowID, wType, wActive, wBookmarkTeam, wAgentCodeIn FROM arch.vwCreditControlBookmark AS vcb WITH (nolock)
	)

	INSERT INTO #RtnTable (
		wAgentCName,
		wAgentCode_Display,
		wAgentCode,
		wLineGrp,
		wIntroducerCredit,
		wOutsideCreditRemark,
		wAgentCodeIn,
		wAmountHKD,
		wOverdueHKD,
		wAlmostDueHKD,
		wActualOverdueAmtHKD,
		wDayPassed,
		wBookmarkTeam,
		wOverdueAmtPc,
		wOverdueOrderPc,
		wLatestContactDT,
		wLatestReminderDt,
		wLastSolutionExpDate,
		wFirstFollowDt,
		wFirstAppointmentDt,
		wFirstSolutionExpDt,
		wPenalty,
		wPenaltyHKD,
		wCredit,
		wCapitalAmt,
		wCreditAmt,
		wMthInterestAmt,
		wCreditCapitalAmt,
		wMasterCasinoCreditAmt,
		wHoldChipAmtHKD,
		wIsFreezedAmtHKD,
		wFreezeStoreAmtHKD,
		wFreezeStoreAmtLineHKD,
		wTtlStoreHKD,
		wCreditExpDay,
		wLastSettleDay,
		wIOUCount,
		wOverdueCount,
		wBadDebtCount,
		wTotPhoneContactCount,
		wPhoneContactCount_Success,
		wPhoneContactCount_Fail,
		wCannotContactDate,
		wLastAppointmentDate,
		wFirstActiveSolutionExpDt,
		wAppointmentCount,
		wFailCount,
		wDisConnectCount,
		wHoldCommCount,
		wIsBlackList,
		wIsBookmark,
		wIsComing,
		wIsAppointmentExpire,
		wIsFollow,
		wIsSolutionExpire,
		wIsExprie,
		wStatus,
		wAppointmentStatus,
		wHasPlan,
		wExpireCreditDate

		)
	SELECT wAgentCName = a.wCName,
		a.wAgentCode_Display,
		a.wAgentCode,
		a.wLineGrp,
		ae.wIntroducerCredit,
		ae.wOutsideCreditRemark,
		iou.wAgentCodeIn,
		iou.wAmountHKD,
		iou.wOverdueHKD,
		iou.wAlmostDueHKD,
		iou.wActualOverdueAmtHKD,
		iou.wDayPassed,
		bk.wBookmarkTeam,
		wOverdueAmtPc = CASE WHEN iou.wAmountHKD = 0 THEN 0 ELSE (iou.wOverdueHKD / CAST(iou.wAmountHKD AS FLOAT)) * 100 END,
		wOverdueOrderPc = CASE WHEN iou.wIOUCount = 0 THEN 0 ELSE (iou.wOverdueCount / CAST(iou.wIOUCount AS FLOAT)) * 100 END,
		c.wLatestContactDT,
		c.wLatestReminderDt,
		c.wLastSolutionExpDate,
		c.wFirstFollowDt,
		c.wFirstAppointmentDt,
		c.wFirstSolutionExpDt,
		wPenalty = ISNULL(ioup.wIOUPenalty, 0),
		wPenaltyHKD = ISNULL(ioup.wIOUPenaltyHKD, 0),
		wCredit = ISNULL(ct.wCapitalAmt, 0) + ISNULL(ct.wCreditAmt, 0) + ISNULL(ct.wMthInterestAmt, 0) + ISNULL(ct.wCreditCapitalAmt, 0) + ISNULL(ct.wMasterCasinoCreditAmt, 0),
		wCapitalAmt = ISNULL(ct.wCapitalAmt, 0),
		wCreditAmt = ISNULL(ct.wCreditAmt, 0),
		wMthInterestAmt = ISNULL(ct.wMthInterestAmt, 0),
		wCreditCapitalAmt = ISNULL(ct.wCreditCapitalAmt, 0),
		wMasterCasinoCreditAmt = ISNULL(ct.wMasterCasinoCreditAmt, 0),
		wHoldChipAmtHKD = ISNULL(ab.wHoldChipAmtHKD, 0),
		wIsFreezedAmtHKD = ISNULL(aif.wIsFreezedAmtHKD, 0),
		wFreezeStoreAmtHKD = ISNULL(af.wFreezeAmtHKD, 0),
		wFreezeStoreAmtLineHKD = ISNULL(af.wFreezeAmtLineHKD, 0),
		wTtlStoreHKD = ISNULL(ab.wStoreCashChipHKD, 0) + ISNULL(ab.wStoreChipHKD, 0) + CASE WHEN ISNULL(comm.wOutStandingCommAmt, 0) < 0 THEN 0 ELSE ISNULL(comm.wOutStandingCommAmt, 0) END,
		ct.wCreditExpDay,
		ae.wLastSettleDay,
		iou.wIOUCount,
		iou.wOverdueCount,
		iou.wBadDebtCount,
		wTotPhoneContactCount = ISNULL(c.wTotPhoneContactCount, 0),
		wPhoneContactCount_Success = ISNULL(c.wPhoneContactCount_Success, 0),
		wPhoneContactCount_Fail = ISNULL(c.wPhoneContactCount_Fail, 0),
		c.wCannotContactDate,
		c.wLastAppointmentDate,
		c.wFirstActiveSolutionExpDt,
		wAppointmentCount = ISNULL(c.wAppointmentCount, 0),
		wFailCount = ISNULL(c.wFailCount, 0),
		c.wDisConnectCount,
		c.wHoldCommCount,
		-- 次序 BlackList > Bookmark > Follow > New
		wIsBlackList = ISNULL(ae.wCreditBlackList, 'N'),
		wIsBookmark = CASE WHEN bk.wBookmarkTeam IS NOT NULL THEN 'Y' ELSE 'N' END,
		wIsComing = CASE WHEN iou.wDayPassed < 0 THEN 'Y' ELSE 'N' END,
		wIsAppointmentExpire = CASE WHEN DATEDIFF(DAY, @sNow, c.wFirstAppointmentDt) = 0 THEN 'Y' ELSE 'N' END,
		wIsFollow = CASE WHEN DATEDIFF(DAY, @sNow, c.wFirstFollowDt) = 0
				AND (
					DATEDIFF(DAY, @sNow, c.wFirstSolutionExpDt) <> 0
					OR c.wFirstSolutionExpDt IS NULL
					) THEN 'Y' ELSE 'N' END,
		wIsSolutionExpire = CASE WHEN DATEDIFF(DAY, @sNow, c.wFirstSolutionExpDt) = 0 THEN 'Y' ELSE 'N' END,
		wIsExprie = CASE WHEN iou.wDayPassed >= 0
				AND (
					DATEDIFF(DAY, @sNow, c.wFirstFollowDt) <> 0
					OR c.wFirstFollowDt IS NULL
					)
				AND (
					DATEDIFF(DAY, @sNow, c.wFirstAppointmentDt) <> 0
					OR c.wFirstAppointmentDt IS NULL
					)
				AND (
					DATEDIFF(DAY, @sNow, c.wFirstSolutionExpDt) <> 0
					OR c.wFirstSolutionExpDt IS NULL
					) THEN 'Y' ELSE 'N' END,
		wStatus = CASE WHEN DATEDIFF(DAY, @sNow, c.wFirstActiveFollowDt) > 0
				OR DATEDIFF(DAY, @sNow, c.wFirstActiveAppointmentDt) > 0
				OR DATEDIFF(DAY, @sNow, c.wFirstActiveSolutionExpDt) > 0 THEN 'T' ELSE 'A' END,
		c.wAppointmentStatus,
		c.wHasPlan,
		ctd.wCreditExpiryDate
	FROM #sResult_IOU iou
	INNER JOIN mAgent a
		ON iou.wAgentCodeIn = a.wAgentCodeIn
	LEFT JOIN cteAgentExt ae
		ON iou.wAgentCodeIn = ae.wAgentCodeIn
	LEFT JOIN cteComm comm
		ON iou.wAgentCodeIn = comm.wAgentCodeIn
	LEFT JOIN cteCredit ct
		ON iou.wAgentCodeIn = ct.wAgentCodeIn
	LEFT JOIN cteAllCreditControlBookmark bk
		ON bk.wAgentCodeIn = iou.wAgentCodeIn
			AND bk.wType = 'AGENT'
			AND bk.wActive = 'A'
			AND bk.wBookmarkTeam = 'A'
	LEFT JOIN cteContact c
		ON c.wAgentCodeIn = iou.wAgentCodeIn
	LEFT JOIN #sResult_Penalty ioup
		ON iou.wAgentCodeIn = ioup.wAgentCodeIn
	LEFT JOIN cteAgentBal ab
		ON ab.wAgentCodeIn = iou.wAgentCodeIn
	LEFT JOIN cteAgentFreeze af
		ON af.wAgentCodeIn = iou.wAgentCodeIn
	LEFT JOIN cteAgentIsFreezed aif
		ON aif.wAgentCodeIn = iou.wAgentCodeIn
	LEFT JOIN cteAgentCreditDate ctd
		ON ctd.wAgentCodeIn = iou.wAgentCodeIn
	WHERE iou.wIsDisplay = 'Y'
		AND a.wAgentLevel > 2
		--AND ISNULL(c.wBlackList, 'N') = 'N'
	ORDER BY CASE WHEN DATEDIFF(DAY, @sNow, c.wFirstActiveFollowDt) > 0
				OR DATEDIFF(DAY, @sNow, c.wFirstActiveAppointmentDt) > 0
				OR DATEDIFF(DAY, @sNow, c.wFirstActiveSolutionExpDt) > 0 THEN 'T' ELSE 'A' END,
		wAgentCode_Display

	----------------------------------------------------------------------------
	-- Category - NEW_CASE
	----------------------------------------------------------------------------
	UPDATE rt
	SET rt.wCategoryLable = 'NEW_CASE'
	--SELECT * 
	FROM #RtnTable rt
	WHERE rt.wLatestContactDT IS NULL -- 新個案

	----------------------------------------------------------------------------
	-- Category - EXPIRY_NORETURN_NOAPPOINTMENT
	----------------------------------------------------------------------------
	UPDATE rt
	SET rt.wCategoryLable = 'EXPIRY_NORETURN_NOAPPOINTMENT'
	--SELECT * 
	FROM #RtnTable rt
	WHERE rt.wCategoryLable IS NULL
		AND wDayPassed > 0 -- 過期
		AND ISNULL(wLastSettleDay, wDayPassed) > 0 -- 無還款
		AND wAppointmentStatus = 'NONE' -- 無約見

	----------------------------------------------------------------------------
	-- Category - FOLLOWING
	----------------------------------------------------------------------------
	UPDATE rt
	SET rt.wCategoryLable = 'FOLLOWING'
	--SELECT * 
	FROM #RtnTable rt
	WHERE rt.wCategoryLable IS NULL
		AND wLatestReminderDt IS NOT NULL -- 跟進中

	----------------------------------------------------------------------------
	-- Category - SOLUTION_EXPIRY
	----------------------------------------------------------------------------
	UPDATE rt
	SET rt.wCategoryLable = 'SOLUTION_EXPIRY'
	--SELECT * 
	FROM #RtnTable rt
	WHERE rt.wCategoryLable IS NULL
		AND wLastSolutionExpDate <= @sNow -- 方案過期

	----------------------------------------------------------------------------
	-- Category - APPOINTMENT
	----------------------------------------------------------------------------
	UPDATE rt
	SET rt.wCategoryLable = 'APPOINTMENT'
	--SELECT * 
	FROM #RtnTable rt
	WHERE rt.wCategoryLable IS NULL
		AND wAppointmentStatus = 'INPROGRESS' -- 約見
		
	----------------------------------------------------------------------------
	-- Category - BADDEBT
	----------------------------------------------------------------------------
	UPDATE rt
	SET rt.wCategoryLable = 'BADDEBT'
	--SELECT * 
	FROM #RtnTable rt
	WHERE rt.wBadDebtCount > 0 -- 約見

--SELECT * FROM #RtnTable rt WHERE rt.wCategoryLable IS NULL

	--------------------------------------------------------------------------------------------------------------------------------------------------------
	
	SELECT ROW_NUMBER() over(ORDER BY mccfs.wFilterGrp, mccfs2.wFilterGrp, mccfs3.wFilterGrp) AS wRecordID,
		mccfs.wFilterGrp AS wFilterGrp_DAY,
		mccfs.wFilterSQLStr AS wFilterSQLStr_DAY,

		mccfs2.wFilterGrp AS wFilterGrp_AMOUNT,
		mccfs2.wFilterSQLStr AS wFilterSQLStr_AMOUNT,

		mccfs3.wFilterGrp AS wFilterGrp_CATEGORY,
		mccfs3.wFilterSQLStr AS wFilterSQLStr_CATEGORY
	INTO #sFilterSetTable
	FROM dbo.mCreditControlFilterSet mccfs
	CROSS JOIN dbo.mCreditControlFilterSet mccfs2
	CROSS JOIN dbo.mCreditControlFilterSet mccfs3
	WHERE mccfs.wVersionNumber = 3
		AND mccfs.wFilterType = 'DAY'
		AND mccfs2.wFilterType = 'AMOUNT'
		AND mccfs3.wFilterType = 'CATEGORY'
		AND mccfs.wFilterSQLStr <> '(1 = 1)'
		AND mccfs2.wFilterSQLStr <> '(1 = 1)'
		AND mccfs3.wFilterSQLStr <> '(1 = 1)'


	Declare @sId INT, @sRecordCnt INT
	SET @sId = 0
	SELECT @sRecordCnt = COUNT(1) FROM #sFilterSetTable sfst

	While (@sId <> @sRecordCnt) 
	BEGIN
		SET @sId += 1;
		DECLARE @sSQLStr NVARCHAR(MAX)
		SELECT @sSQLStr = CONCAT('UPDATE rt SET ',
								 'rt.wFilterGrp_DAY = ', sfst.wFilterGrp_DAY, 
								 ', rt.wFilterGrp_AMOUNT = ', sfst.wFilterGrp_AMOUNT,
								 ', rt.wFilterGrp_CATEGORY = ', sfst.wFilterGrp_CATEGORY,
								 ' FROM #RtnTable rt',
								 ' WHERE ', REPLACE(sfst.wFilterSQLStr_DAY, N'<wAlice>.<wFieldName>', N'rt.wDayPassed'),
								 ' AND ', REPLACE(sfst.wFilterSQLStr_AMOUNT, N'<wAlice>.<wFieldName>', N'rt.wOverdueHKD'),
								 ' AND ', REPLACE(sfst.wFilterSQLStr_CATEGORY, N'<wAlice>.<wFieldName>', N'rt.wCategoryLable')
								 )
		FROM #sFilterSetTable sfst
		WHERE wRecordID = @sId
		--

		EXEC (@sSQLStr)

	END 

	SELECT rt.wAgentCName ,
           rt.wAgentCode_Display ,
           rt.wAgentCode ,
           rt.wLineGrp ,
           rt.wIntroducerCredit ,
           rt.wOutsideCreditRemark ,
           rt.wAgentCodeIn ,
           rt.wAmountHKD ,
           rt.wOverdueHKD ,
           rt.wAlmostDueHKD ,
           rt.wActualOverdueAmtHKD ,
           rt.wDayPassed ,
           rt.wBookmarkTeam ,
           rt.wOverdueAmtPc ,
           rt.wOverdueOrderPc ,
           rt.wLatestContactDT ,
           rt.wLatestReminderDt ,
		   rt.wLastSolutionExpDate , 
           rt.wFirstFollowDt ,
           rt.wFirstAppointmentDt ,
           rt.wFirstSolutionExpDt ,
           rt.wPenalty ,
           rt.wPenaltyHKD ,
           rt.wCredit ,
           rt.wCapitalAmt ,
           rt.wCreditAmt ,
           rt.wMthInterestAmt ,
           rt.wCreditCapitalAmt ,
           rt.wMasterCasinoCreditAmt ,
           rt.wHoldChipAmtHKD ,
           rt.wIsFreezedAmtHKD ,
           rt.wFreezeStoreAmtHKD ,
           rt.wFreezeStoreAmtLineHKD ,
           rt.wTtlStoreHKD ,
           rt.wCreditExpDay ,
           rt.wLastSettleDay ,
           rt.wIOUCount ,
           rt.wOverdueCount ,
		   rt.wBadDebtCount ,
		   rt.wTotPhoneContactCount,
		   rt.wPhoneContactCount_Success,
		   rt.wPhoneContactCount_Fail,
		   rt.wCannotContactDate,
		   rt.wLastAppointmentDate,
		   rt.wFirstActiveSolutionExpDt,
           rt.wAppointmentCount ,
           rt.wFailCount ,
           rt.wDisConnectCount ,
           rt.wHoldCommCount ,
           rt.wIsBlackList ,
           rt.wIsBookmark ,
           rt.wIsComing ,
           rt.wIsAppointmentExpire ,
           rt.wIsFollow ,
           rt.wIsSolutionExpire ,
           rt.wIsExprie ,
           rt.wStatus ,
           rt.wAppointmentStatus ,
           rt.wHasPlan ,
           rt.wExpireCreditDate ,
           rt.wCategoryLable ,
           mccfs.wDesc AS wFilterGrp_DAY_CName ,
           mccfs.wDesc_Eng AS wFilterGrp_DAY_EName ,
           rt.wFilterGrp_DAY ,
           mccfs2.wDesc AS wFilterGrp_AMOUNT_CName ,
           mccfs2.wDesc_Eng AS wFilterGrp_AMOUNT_EName ,
           rt.wFilterGrp_AMOUNT ,
           mccfs3.wDesc AS wFilterGrp_CATEGORY_CName ,
           mccfs3.wDesc_Eng AS wFilterGrp_CATEGORY_EName ,
           rt.wFilterGrp_CATEGORY
	FROM #RtnTable rt
	LEFT JOIN dbo.mCreditControlFilterSet mccfs -- For display
		ON rt.wFilterGrp_DAY = mccfs.wFilterGrp
			AND mccfs.wVersionNumber = 3
			AND mccfs.wFilterType = 'DAY'
	LEFT JOIN dbo.mCreditControlFilterSet mccfs2 -- For display
		ON rt.wFilterGrp_AMOUNT = mccfs2.wFilterGrp
			AND mccfs2.wVersionNumber = 3
			AND mccfs2.wFilterType = 'AMOUNT'
	LEFT JOIN dbo.mCreditControlFilterSet mccfs3 -- For display
		ON rt.wFilterGrp_CATEGORY = mccfs3.wFilterGrp
			AND mccfs3.wVersionNumber = 3
			AND mccfs3.wFilterType = 'CATEGORY'
	WHERE rt.wCategoryLable IS NOT NULL

	--SELECT rt.wFilterGrp_DAY,
	--	rt.wFilterGrp_AMOUNT,
	--	rt.wFilterGrp_CATEGORY,
	--	SUM(rt.wAmountHKD),
	--	COUNT(1) AS wCount
	--FROM #RtnTable rt
	--GROUP BY rt.wFilterGrp_DAY,
	--	rt.wFilterGrp_AMOUNT,
	--	rt.wFilterGrp_CATEGORY

	IF OBJECT_ID('tempdb..#RtnTable') IS NOT NULL
		DROP TABLE #RtnTable

	IF OBJECT_ID('tempdb..#sResult_IOU') IS NOT NULL
		DROP TABLE #sResult_IOU

	IF OBJECT_ID('tempdb..#sAgentFilter') IS NOT NULL
		DROP TABLE #sAgentFilter

	IF OBJECT_ID('tempdb..#sAgentGrouping') IS NOT NULL
		DROP TABLE #sAgentGrouping

	IF OBJECT_ID('tempdb..#sLabel') IS NOT NULL
		DROP TABLE #sLabel

	IF OBJECT_ID('tempdb..#sResult_Penalty') IS NOT NULL
		DROP TABLE #sResult_Penalty

	IF OBJECT_ID('tempdb..#sFilterSetTable') IS NOT NULL
		DROP TABLE #sFilterSetTable

	--#sCurrRate
	--
END



GO

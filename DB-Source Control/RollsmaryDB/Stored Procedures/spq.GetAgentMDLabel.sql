SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetAgentMDLabel] (
	@pAgentCodeIn VARCHAR(14)
)
AS
BEGIN

	SET NOCOUNT ON;
	DECLARE 
		@sCurYearMth			VARCHAR(6),
		@sCurDateTime			DATETIME2(7),
		@sCurMonthStartDateTime DATETIME2(7),
		@sCurMonthEndDateTime   DATETIME2(7),
		@sCurMonthStartDate     DATE,
		@sCurMonthEndDate       DATE,
		@sDefaultMainCompNo		INT = 95,
		@sDefaultMainCageCodeIn VARCHAR(14),
		@sLastMth				VARCHAR(6), 
		@sLast2Mth				VARCHAR(6), 
		@sLast3Mth				VARCHAR(6)

	DECLARE @ResultData TABLE (
		wAgentCodeIn VARCHAR(14),
		wLabel NVARCHAR(50),
		wSeq INT,
		wTextColor VARCHAR(20),
		wBGColor VARCHAR(20),
		wTitle NVARCHAR(100)
		);

	--SELECT * FROM @ResultData
	--RETURN

	CREATE TABLE #sTmpAgentList(
		wUsrRiD BIGINT,
		wRole VARCHAR(30),
		wAgentCodeIn VARCHAR(14)
	)

	-- 跟進戶口
	CREATE TABLE #sTmpAgentListAmt(
		wAgentCodeIn VARCHAR(14),
		wRollingHKD NUMERIC(18,4),--轉碼數，包括下線
		wCreditAmt	NUMERIC(18,4),  --批額戶口
		wCreditCapitalAmt	NUMERIC(18,4),	--U可簽額
		wCreditAmtYellow	NUMERIC(18,4),	--營運
		wCreditAmtForeign	NUMERIC(18,4),	--海外
		wOutstandingIOU	NUMERIC(18,4), -- IOU數
		wRollingRatio NUMERIC(18,4),--轉碼倍數
		wLineGroup NVARCHAR(10), --線組
		wIsOverdue VARCHAR(1), --是否過期
		wDayPassed INT,  --過期天數
		wIsPlaceIn VARCHAR(1),--Y表示已入場，N表示未入場
		wPlaceInDayPassed INT, --對上1次入場天數
		wIsCredit VARCHAR(1),--Y表示批額戶口，N表示不是批額戶口
		wIsContact VARCHAR(1) --Y表示已經接觸,N表示沒接觸過
	)

	--當前整年的時間
	CREATE TABLE #sSettlePeriod(
		wYear VARCHAR(4),
		wMonth VARCHAR(2),
		wStartDate DATE,
		wEndDate DATE,
		wStartDateTime DATETIME2(7),
		wEndDateTime DATETIME2(7)
	)

	--跟進戶口的下線
	CREATE TABLE #sTmpGrpLevelList(
		wAgentCodeIn VARCHAR(14),
		wLvlAgentCodeIn VARCHAR(14),
		wUsrRiD BIGINT,
		wRole VARCHAR(30),
	)

	--當前港幣的匯率
	CREATE TABLE #sTmpCurrRate(
		wCurrCode VARCHAR(3),
		wFxRate DECIMAL(18,6)
	)

	CREATE TABLE #sAgentLabel (
		wAgentCodeIn VARCHAR(14),
		wLabel NVARCHAR(50),
		wSeq INT,
		wTextColor VARCHAR(20),
		wBGColor VARCHAR(20),
		wTitle NVARCHAR(100)
	)

	CREATE TABLE #sAgentBalLst (
		wAgentCodeIn	VARCHAR(14),
		wYearMth		VARCHAR(6),
		wRolling		NUMERIC(22,4),
		wWinLoss		NUMERIC(22,4)
	)

	--獲取當前月份
	SET @sCurDateTime = dbo.fnUTC8Now();	
	SET @sCurYearMth = CONVERT(VARCHAR(6), @sCurDateTime, 112);
	SET @sLastMth = FORMAT(DATEADD(month, -1, @sCurDateTime), 'yyyyMM')
	SET @sLast2Mth = FORMAT(DATEADD(month, -2, @sCurDateTime), 'yyyyMM')
	SET @sLast3Mth = FORMAT(DATEADD(month, -3, @sCurDateTime), 'yyyyMM')
	
	--直接用澳門中央賬房來獲取時間，因為每個月的31號都算下一個月
	SET @sDefaultMainCompNo = 95
	SELECT @sDefaultMainCageCodeIn = wCageCodeIn
	FROM dbo.mCage
	WHERE wCompNo = @sDefaultMainCompNo AND
		  wCageCode = '001'

	INSERT INTO #sSettlePeriod(wYear,wMonth,wStartDate,wEndDate,wStartDateTime,wEndDateTime)
	SELECT sp.wYear,sp.wMonth,sp.wStartDate,sp.wEndDate,sp.wStartDateTime,sp.wEndDateTime
	FROM dbo.mSettlePeriod sp WITH(NOLOCK)
	WHERE sp.wCompNo = @sDefaultMainCompNo AND
		  sp.wCageCodeIn = @sDefaultMainCageCodeIn AND
		  sp.wYear = LEFT(@sCurYearMth,4)

	--本月的開始時間和結束時間
	SELECT @sCurMonthStartDate = sp.wStartDate, @sCurMonthEndDate = sp.wEndDate,
		   @sCurMonthStartDateTime = sp.wStartDateTime,@sCurMonthEndDateTime = sp.wEndDateTime
	FROM #sSettlePeriod sp
	WHERE @sCurDateTime BETWEEN sp.wStartDateTime AND sp.wEndDateTime

	--當前所有貨幣換成港幣的匯率
	INSERT INTO #sTmpCurrRate(wCurrCode,wFxRate)        
	SELECT wCurrCode,wFxRate FROM dbo.fnGetCurrList_All('','HKD','','')

	--獲取戶口
	INSERT INTO #sTmpAgentList(wUsrRiD,wRole,wAgentCodeIn)
	SELECT etm.wUsrRID,etm.wRole,maf.wAgentCodeIn
	FROM dbo.eTeamMembers etm WITH(NOLOCK)
	INNER JOIN dbo.mAgentFollowDtl mafd WITH(NOLOCK) 
		ON mafd.wUsrRid = etm.wUsrRID
	INNER JOIN dbo.mAgentFollow maf WITH(NOLOCK) 
		ON maf.wOrgRID = mafd.wAgentFollowRid
	LEFT JOIN dbo.mAgent ma WITH(NOLOCK) 
		ON ma.wAgentCodeIn = maf.wAgentCodeIn
	WHERE 
		  etm.wStatus = 'A' 
		  AND etm.wYearMth = '' 
		  AND maf.wStatus = 'A' 
		  AND maf.wYearMth = '' 
		  AND mafd.wUsrRid = etm.wUsrRID 
		  AND mafd.wStatus = 'A' 
		  AND mafd.wYearMth = '' 
		  AND (maf.wAgentCodeIn = @pAgentCodeIn OR @pAgentCodeIn = 'ALL')
	GROUP BY etm.wUsrRID,etm.wRole,maf.wAgentCodeIn

	--獲取戶口的所有下線
	INSERT INTO #sTmpGrpLevelList(wAgentCodeIn,wLvlAgentCodeIn,wUsrRiD,wRole)
	SELECT mal.wAgentCodeIn,mal.wLvlAgentCodeIn,tal.wUsrRiD,tal.wRole
	FROM dbo.mAgentLevel mal WITH(NOLOCK)
	INNER JOIN #sTmpAgentList tal ON tal.wAgentCodeIn = mal.wLvlAgentCodeIn
	WHERE ISNULL(mal.wExpireYearMth,'') = ''

	;WITH cteAgentBal AS (
		SELECT 
			stal.wAgentCodeIn, 
			mabrd.wYearMth, 
			SUM(mabrd.wRollingAPlayHKD + mabrd.wRollingBPlayHKD + mabrd.wForeignTranHKD) AS wRolling,  
			SUM(mabrd.wWinLossAPlayHKD + mabrd.wWinLossBPlayHKD) AS wWinLoss
		FROM dbo.mAgentBalRollingDay mabrd
		INNER JOIN #sTmpAgentList stal
			ON stal.wAgentCodeIn = mabrd.wAgentCodeIn
		WHERE 
			mabrd.wYearMth IN (@sCurYearMth, @sLastMth, @sLast2Mth, @sLast3Mth)
		GROUP BY 
			stal.wAgentCodeIn, 
			mabrd.wYearMth
		
		UNION ALL
		
		SELECT 
			eotds.wAgentCodeIn,
			msp.wYear + msp.wMonth AS wYearMth,
			SUM(eotds.wRolling * eotds.wMutiplyPercentage / 100 * sfrl.wFxRate) AS wRolling, 
			SUM(eotds.wWinLoss * eotds.wMutiplyPercentage / 100 * sfrl.wFxRate) AS wWinLoss
		FROM opt.eOPTranDtlSection eotds
		INNER JOIN #sTmpAgentList sal
			ON sal.wAgentCodeIn = eotds.wAgentCodeIn
		INNER JOIN #sTmpCurrRate sfrl
			ON eotds.wSettleCurrCode = sfrl.wCurrCode
		INNER JOIN dbo.mSettlePeriod msp
			ON msp.wPeriodCodeIn = eotds.wPeriodCodeIn
		WHERE 
			eotds.wStatusOperate NOT IN ('4', '9')
			AND msp.wYear + msp.wMonth IN (@sCurYearMth, @sLastMth, @sLast2Mth, @sLast3Mth)
		GROUP BY
			eotds.wAgentCodeIn,
			msp.wYear + msp.wMonth
	)
	INSERT INTO #sAgentBalLst ( wAgentCodeIn, wYearMth, wRolling, wWinLoss )
	SELECT 
		c.wAgentCodeIn, 
		c.wYearMth, 
		SUM(c.wRolling), 
		SUM(c.wWinLoss) 
	FROM cteAgentBal c
	GROUP BY c.wAgentCodeIn, c.wYearMth


	--批額
	;WITH cteAgentCredit --判斷是否有批額 參考: [spq].[GetAgentSummaryCredit_UpLvl]
		AS (
			SELECT ac.wAgentCodeIn, 
				   ISNULL(CAST(ac.wCreditAmt AS NUMERIC(18, 4)), 0) AS wCreditAmt, 
				   ISNULL(CAST(ac.wCreditAmtYellow AS NUMERIC(18, 4)),  0) AS wCreditAmtYellow, 
				   ISNULL(CAST(ac.wCreditAmtForeign AS NUMERIC(18, 4)), 0) AS wCreditAmtForeign, 
				   ISNULL(CAST(ac.wCreditCapitalAmt AS NUMERIC(18, 4)), 0) AS wCreditCapitalAmt
			FROM (
				SELECT a.wAgentCodeIn,
					wCreditAmt = SUM(ISNULL(wCreditAmt, 0) * ISNULL(mcp.wFxRate, 1)),
					wCreditCapitalAmt = SUM(ISNULL(wCreditCapitalAmt, 0) * ISNULL(mcp.wFxRate, 1)),
					wCreditAmtYellow = SUM(ISNULL(wCreditAmtYellow, 0)),
					wCreditAmtForeign = SUM(ISNULL(wCreditAmtForeign, 0))
				FROM mAgent a WITH (NOLOCK)
				LEFT JOIN eCreditTran ct WITH (NOLOCK)
					ON a.wAgentCodeIn = ct.wAgentCodeIn
						AND ct.wStatus = 'O'
				LEFT JOIN #sTmpCurrRate mcp -- use 日rate					
					ON ct.wCurrCode = mcp.wCurrCode
				WHERE a.wStatus <> 'T'
					AND a.wType = 'AGENT'
				GROUP BY a.wAgentCodeIn
				) AS ac	
			INNER JOIN (
				SELECT wAgentCodeIn
				FROM #sTmpAgentList
				GROUP BY wAgentCodeIn
				) al
				ON al.wAgentCodeIn = ac.wAgentCodeIn		
		),
		cteCreditRtn AS (
			SELECT wAgentCodeIn,
				wType,
				wAmount
			FROM cteAgentCredit
			UNPIVOT(wAmount FOR wType IN ([wCreditAmt], [wCreditCapitalAmt], [wCreditAmtYellow], [wCreditAmtForeign])) pv
		)
	INSERT INTO #sTmpAgentListAmt( 
		wAgentCodeIn ,
	    wRollingHKD ,
	    wCreditAmt ,
	    wCreditCapitalAmt ,
	    wCreditAmtYellow ,
	    wCreditAmtForeign ,
		wOutstandingIOU,
	    wRollingRatio,
		wLineGroup,
		wIsOverdue,
		wDayPassed,
		wIsPlaceIn,
		wPlaceInDayPassed,
		wIsCredit,
		wIsContact
	)
	SELECT  
		sa.wAgentCodeIn,
		0,
		wCreditAmt = SUM(CASE WHEN rt.wType = 'wCreditAmt' THEN rt.wAmount ELSE 0 END),			--信貸額
		wCreditCapitalAmt = SUM(CASE WHEN rt.wType = 'wCreditCapitalAmt' THEN rt.wAmount ELSE 0 END),	--可簽額
		wCreditAmtYellow = SUM(CASE WHEN rt.wType = 'wCreditAmtYellow' THEN rt.wAmount ELSE 0 END),     --營運額
		wCreditAmtForeign = SUM(CASE WHEN rt.wType = 'wCreditAmtForeign' THEN rt.wAmount ELSE 0 END),	--海外額
		0,
		0,
		'',
		'',
		0,
		'',
		0,
		'',
		''
	FROM #sTmpAgentList sa
	LEFT JOIN cteCreditRtn rt ON sa.wAgentCodeIn = rt.wAgentCodeIn	
	GROUP BY sa.wAgentCodeIn


	UPDATE tala
	SET	tala.wIsCredit = IIF(wCreditAmt > 0 OR wCreditCapitalAmt > 0 OR wCreditAmtYellow > 0 OR wCreditAmtForeign > 0,'N','Y')
	FROM #sTmpAgentListAmt tala

	--判斷是否過期
	;WITH ctemAgentIOU AS (
		SELECT tala.wAgentCodeIn,
				ai.wOutstanding,
			   (CASE WHEN DATEADD(DAY, ai.wCreditDay - 1, ISNULL(ai.wCheckOutDateTime,ai.wCurDateTime)) < @sCurDateTime AND ai.wCheckOutDateTime IS NOT NULL THEN 'Y' ELSE 'N' END) AS wIsOverdue,
			   (CASE WHEN ai.wMType IN ( 'Y', 'F' ) THEN DATEDIFF(DAY, ISNULL(ai.wCheckOutDateTime, ai.wCurDateTime), @sCurDateTime) - ISNULL(ai.wCreditDay, 0) + 1
						   ELSE DATEDIFF(DAY, ai.wCurDateTime, @sCurDateTime) - ISNULL(ai.wCreditDay, 0) + 1 END) AS wDayPassed
		FROM #sTmpAgentListAmt tala
		LEFT JOIN dbo.mAgentIOU ai ON ai.wAgentCodeIn = tala.wAgentCodeIn
	)
	
	UPDATE tala
	SET tala.wIsOverdue = ISNULL(ai.wIsOverdue,''),
		tala.wDayPassed = ISNULL(ai.wDayPassed,0),
		tala.wOutstandingIOU = ISNULL(ai.wOutstanding, 0)
	FROM #sTmpAgentListAmt tala
	LEFT JOIN ctemAgentIOU ai ON ai.wAgentCodeIn = tala.wAgentCodeIn


	;WITH cteData AS( --轉碼數和轉碼倍數   轉碼倍數 = 轉碼數/批額數
		SELECT tl.wLvlAgentCodeIn,ISNULL(SUM(otds.wMutiplyPercentage/100 * otds.wRolling * tcr.wFxRate),0) AS wRollingHKD
		FROM opt.eOPTranDtlSection otds WITH(NOLOCK)
		INNER JOIN #sTmpCurrRate tcr ON tcr.wCurrCode = otds.wSettleCurrCode
		INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = otds.wAgentCodeIn
		WHERE otds.wStatusOperate NOT IN ('4', '9') AND
			  SUBSTRING(otds.wPeriodCodeIn,4,6) = @sCurYearMth
		GROUP BY tl.wLvlAgentCodeIn

		UNION ALL

		SELECT tl.wLvlAgentCodeIn,ISNULL(SUM(mabrd.wRollingAPlayHKD + mabrd.wRollingBPlayHKD + mabrd.wForeignTranHKD),0) AS wRollingHKD
		FROM dbo.mAgentBalRollingDay mabrd WITH(NOLOCK)
		INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
		WHERE mabrd.wYearMth = @sCurYearMth 
		GROUP BY tl.wLvlAgentCodeIn
	),cteAgentData AS(
		SELECT cd.wLvlAgentCodeIn,ISNULL(SUM(wRollingHKD),0) AS wRollingHKD
		FROM cteData cd
		GROUP BY cd.wLvlAgentCodeIn
	)

	UPDATE tala
	SET tala.wRollingHKD = ISNULL(ad.wRollingHKD,0),
		tala.wRollingRatio = IIF(ISNULL(wCreditAmt + wCreditCapitalAmt + wCreditAmtYellow + wCreditAmtForeign,0) = 0,0,ISNULL(ad.wRollingHKD,0)/(wCreditAmt + wCreditCapitalAmt + wCreditAmtYellow + wCreditAmtForeign))
	FROM #sTmpAgentListAmt tala
	LEFT JOIN cteAgentData ad ON ad.wLvlAgentCodeIn = tala.wAgentCodeIn



	--判斷Agent是否入場
	--;WITH cteHaveRollTranAgent AS(
	--	SELECT tgll.wLvlAgentCodeIn
	--	FROM dbo.eRollTranDtl ertd WITH(NOLOCK)			
	--	INNER JOIN #sTmpGrpLevelList tgll ON tgll.wAgentCodeIn = ertd.wAgentCodeIn
	--	WHERE ertd.wYear + ertd.wMonth = @sCurYearMth
	--		AND ertd.wSettleInstantTranNo = ''
	--	GROUP BY tgll.wLvlAgentCodeIn
	--)

	--UPDATE tala
	--SET tala.wIsPlaceIn = IIF(hrta.wLvlAgentCodeIn IS NULL,'N','Y')
	--FROM #sTmpAgentListAmt tala
	--LEFT JOIN cteHaveRollTranAgent hrta ON hrta.wLvlAgentCodeIn = tala.wAgentCodeIn


	;WITH cteRollTranInTimeAgent AS (
		SELECT tgll.wLvlAgentCodeIn, DATEDIFF(DAY, MAX(ertd.wRollDateTime), @sCurDateTime) AS wDayPassed, MAX(ertd.wYear + ertd.wMonth) AS wYearMth
		FROM dbo.eRollTranDtl ertd WITH(NOLOCK)			
		INNER JOIN #sTmpGrpLevelList tgll ON tgll.wAgentCodeIn = ertd.wAgentCodeIn
		WHERE 
			ertd.wRollDateTime > DATEADD(day, -200, CONVERT (date, @sCurDateTime))
			AND ertd.wSettleInstantTranNo = ''
		GROUP BY tgll.wLvlAgentCodeIn
	),
	cteHaveRollTranAgent AS(
		SELECT ertd.wLvlAgentCodeIn
		FROM cteRollTranInTimeAgent ertd
		WHERE ertd.wYearMth = @sCurYearMth
	)
	UPDATE tala
	SET 
		tala.wIsPlaceIn = IIF(hrta.wLvlAgentCodeIn IS NULL,'N','Y'),
		tala.wPlaceInDayPassed = ISNULL(rtta.wDayPassed, 0)
	FROM #sTmpAgentListAmt tala
	LEFT JOIN cteRollTranInTimeAgent rtta ON rtta.wLvlAgentCodeIn = tala.wAgentCodeIn
	LEFT JOIN cteHaveRollTranAgent hrta ON hrta.wLvlAgentCodeIn = tala.wAgentCodeIn

	--判斷Agen是否接觸過
	;WITH cteAgentContactCurrentMonth AS(
		SELECT ac.wAgentCodeIn
        FROM dbo.eAgentContact ac
		INNER JOIN #sTmpAgentListAmt tal ON tal.wAgentCodeIn = ac.wAgentCodeIn
        WHERE ac.wContactDateTime BETWEEN @sCurMonthStartDateTime AND @sCurMonthEndDateTime AND
                ac.wStatus = 'A'
		GROUP BY ac.wAgentCodeIn
    )
	UPDATE tala
	SET tala.wIsContact = IIF(accm.wAgentCodeIn IS NULL,'N','Y')
	FROM #sTmpAgentListAmt tala
	LEFT JOIN cteAgentContactCurrentMonth accm ON accm.wAgentCodeIn = tala.wAgentCodeIn


	/*
		L	本月未入場未接觸
		L	本月已入場未接觸
		L	本月有入場下數未禮遇
		L	突破記錄
		L	有批額未使用
		L	本月批額倍數未夠3倍
		L	需求個案跟進中

		H	180天以上沒有進場
		H	90天以上沒有進場
		H	60天以上沒有進場
		H	過期30天沒接觸
		H	投訴個案跟進中
	
	*/

	INSERT INTO #sAgentLabel ( wAgentCodeIn, wLabel, wSeq, wTextColor, wBGColor, wTitle )		
	SELECT stala.wAgentCodeIn, 'CREDITROLLINGRATIONON3TIME', 21, '', '', N'本月批額倍數未夠3倍'
	FROM #sTmpAgentListAmt stala
	GROUP BY stala.wAgentCodeIn
	HAVING IIF(ISNULL(SUM(wCreditAmt + wCreditCapitalAmt + wCreditAmtYellow + wCreditAmtForeign),0) = 0,0,
				(ISNULL(SUM(ISNULL(wRollingHKD,0)),0)/SUM(wCreditAmt + wCreditCapitalAmt + wCreditAmtYellow + wCreditAmtForeign))) < 3


	INSERT INTO #sAgentLabel ( wAgentCodeIn, wLabel, wSeq, wTextColor, wBGColor, wTitle )		
	SELECT 
		stala.wAgentCodeIn, 
		CASE WHEN stala.wPlaceInDayPassed >= 180 THEN N'180NOPLACEIN' ELSE 
			CASE WHEN stala.wPlaceInDayPassed >= 90 THEN N'90NOPLACEIN' 
			ELSE N'60NOPLACEIN' END 
		END, 
		CASE WHEN stala.wPlaceInDayPassed >= 180 THEN 22 ELSE 
				CASE WHEN stala.wPlaceInDayPassed >= 90 THEN 23
				ELSE 24 END 
			END, 
		'', 
		'', 
		CASE WHEN stala.wPlaceInDayPassed >= 180 THEN N'180天以上沒有進場' ELSE 
			CASE WHEN stala.wPlaceInDayPassed >= 90 THEN N'90天以上沒有進場' 
			ELSE N'60天以上沒有進場' END 
		END
	FROM #sTmpAgentListAmt stala
	WHERE stala.wPlaceInDayPassed >= 60

	--需求跟進中
	INSERT INTO #sAgentLabel ( wAgentCodeIn, wLabel, wSeq, wTextColor, wBGColor, wTitle )		
	SELECT tal.wAgentCodeIn, 'ADVICEINPROGRESS', 25, '', '', N'需求個案跟進中'
	FROM CRM.dbo.eAdvice a
	INNER JOIN #sTmpAgentList tal ON tal.wAgentCodeIn = a.wAgentCodeIn
	WHERE    a.wDate BETWEEN @sCurMonthStartDate AND @sCurMonthEndDate AND
				a.wStatus = 'A' AND
				a.wAdviceStatus = 'INPROGRESS'


	--投訴跟進中
	INSERT INTO #sAgentLabel ( wAgentCodeIn, wLabel, wSeq, wTextColor, wBGColor, wTitle )
	SELECT tal.wAgentCodeIn, 'COMPLAINTINPROGRESS', 26, '', '', N'投訴個案跟進中'
	FROM CRM.dbo.eComplaint c 
	INNER JOIN #sTmpAgentList tal ON tal.wAgentCodeIn = c.wAgentCodeIn
	WHERE   c.wTranDt BETWEEN @sCurMonthStartDateTime AND @sCurMonthEndDateTime AND
			c.wStatus = 'A' AND
			c.wComplaintStatus = 'PROGRESS'


	--未入場,沒接觸(本月)
	INSERT INTO #sAgentLabel ( wAgentCodeIn, wLabel, wSeq, wTextColor, wBGColor, wTitle )
	SELECT tal.wAgentCodeIn, 'NOPLACEINNOCONTACT', 27, '', '', N'本月未入場未接觸'
	FROM	#sTmpAgentListAmt tal
	WHERE	tal.wIsPlaceIn = 'N' AND
			tal.wIsContact = 'N'

	--已入場，沒接觸(本月)
	INSERT INTO #sAgentLabel ( wAgentCodeIn, wLabel, wSeq, wTextColor, wBGColor, wTitle )
	SELECT tala.wAgentCodeIn, 'PLACEINNOCONTACT', 28, '', '', N'本月已入場未接觸'
	FROM	#sTmpAgentListAmt tala
	WHERE	tala.wIsPlaceIn = 'Y' AND
			tala.wIsContact = 'N'

	--過期30天，沒接觸(本月)
	INSERT INTO #sAgentLabel ( wAgentCodeIn, wLabel, wSeq, wTextColor, wBGColor, wTitle )
	SELECT tala.wAgentCodeIn, '30RETURNNOCONTACT', 29, '', '', N'過期30天沒接觸'
	FROM     #sTmpAgentListAmt tala
	WHERE   tala.wDayPassed > 30 AND
			tala.wIsContact = 'N'

	--入場禮遇     (跟進戶口已入場有CRM禮遇及無禮遇的獨立戶口%)
	;WITH cteCRMGift AS(
		SELECT tala.wAgentCodeIn,SUM(gf.wAmount * tcr.wFxRate) AS wRollingHKD
		FROM #sTmpAgentListAmt tala
		INNER JOIN #sTmpGrpLevelList tgll ON tgll.wLvlAgentCodeIn = tala.wAgentCodeIn
		INNER JOIN CRM.dbo.eGift gf WITH(NOLOCK) ON gf.wReqAgentCodeIn = tgll.wAgentCodeIn
		INNER JOIN #sTmpCurrRate tcr ON tcr.wCurrCode = gf.wCurrCode
		WHERE CONVERT(VARCHAR(6), CAST(gf.wDate AS DATETIME2), 112) = @sCurYearMth AND
				tala.wIsPlaceIn = 'Y'
		GROUP BY tala.wAgentCodeIn
	)

	INSERT INTO #sAgentLabel ( wAgentCodeIn, wLabel, wSeq, wTextColor, wBGColor, wTitle )
	SELECT tala.wAgentCodeIn, 'LOSSWITHOUTGIFT', 30, '', '', N'本月有入場下數未禮遇'
	FROM #sTmpAgentListAmt tala
	INNER JOIN #sAgentBalLst sabl
		ON sabl.wAgentCodeIn = tala.wAgentCodeIn
		AND sabl.wYearMth = @sCurYearMth
	LEFT JOIN cteCRMGift cg 
		ON cg.wAgentCodeIn = tala.wAgentCodeIn
	WHERE 
		tala.wIsPlaceIn = 'Y'
		AND sabl.wWinLoss < 0
		AND cg.wAgentCodeIn IS NULL

	-- 有批額未使用
	INSERT INTO #sAgentLabel ( wAgentCodeIn, wLabel, wSeq, wTextColor, wBGColor, wTitle )
	SELECT tala.wAgentCodeIn, 'CREDITUNUSED', 31, '', '', N'有批額未使用'
	FROM #sTmpAgentListAmt tala
	WHERE
		tala.wCreditAmt + wCreditCapitalAmt + wCreditAmtYellow + wCreditAmtForeign > 0
		AND tala.wOutstandingIOU = 0

	-- 突破記錄
	INSERT INTO #sAgentLabel ( wAgentCodeIn, wLabel, wSeq, wTextColor, wBGColor, wTitle )
	SELECT 
		lb3.wAgentCodeIn, 'ROLLINGBREAKTHROUGH', 31, '', '', N'突破記錄'
	FROM #sAgentBalLst lb3
	INNER JOIN #sAgentBalLst lb2
		ON lb2.wAgentCodeIn = lb3.wAgentCodeIn
		AND lb2.wYearMth = @sLast2Mth
	INNER JOIN #sAgentBalLst lb
		ON lb.wAgentCodeIn = lb3.wAgentCodeIn
		AND lb.wYearMth = @sLastMth
	WHERE 
		lb3.wYearMth = @sLast3Mth
		AND ISNULL(lb3.wRolling, 0) < ISNULL(lb2.wRolling, 0)
		AND ISNULL(lb2.wRolling, 0) < ISNULL(lb.wRolling, 0)
		AND ISNULL(lb3.wRolling, 0) <> 0
		AND ISNULL(lb2.wRolling, 0) <> 0
		AND ISNULL(lb.wRolling, 0) <> 0

	SELECT sal.wAgentCodeIn, sal.wLabel, sal.wSeq, sal.wTextColor, sal.wBGColor, sal.wTitle FROM #sAgentLabel sal

	IF OBJECT_ID('tempdb..#sTmpCurrRate') IS NOT NULL
		DROP TABLE #sTmpCurrRate
	IF OBJECT_ID('tempdb..#sTmpAgentListAmt') IS NOT NULL
		DROP TABLE #sTmpAgentListAmt
	IF OBJECT_ID('tempdb..#sSettlePeriod') IS NOT NULL
		DROP TABLE #sSettlePeriod
	IF OBJECT_ID('tempdb..#sTmpGrpLevelList') IS NOT NULL
		DROP TABLE #sTmpGrpLevelList
	IF OBJECT_ID('tempdb..#sTmpAgentList') IS NOT NULL
		DROP TABLE #sTmpAgentList
	IF OBJECT_ID('tempdb..#sAgentLabel') IS NOT NULL
		DROP TABLE #sAgentLabel
	IF OBJECT_ID('tempdb..#sAgentBalLst') IS NOT NULL
		DROP TABLE #sAgentBalLst

END;

GO

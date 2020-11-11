SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptCreditControlStatusList]
/*
		版面: 授信戶口信貸概況報表
		Remark :
		exec [spq].[GetRptCreditControlStatusList] 'q'

*/
@pLineGrp VARCHAR(10)	--20170516 R#30577 加上wLineGrp處理
AS
BEGIN
	SET NOCOUNT ON;
    

    DECLARE 
    	@sNow		DATETIME2,
        @sYearMth	VARCHAR(6),
		@sNoReturnFm Int,
		@sNoReturnTo Int
    

	/* for demo
	DECLARE @sRtnLst  AS TABLE
	(
		wLineGrp	nvarchar(10) ,
		wStatus	nvarchar(100) ,
		wBookmark	char(1) ,
		wAgentCode_Display	nvarchar(30) ,
		wCName	nvarchar(50) ,
		wTel	nvarchar(150) ,
		wAmountHKD	numeric(18,4) ,
		wOverdueHKD	numeric(18,4) ,
		wLongestDay	int  ,
		wNoReturn	varchar(1) ,
		wCredit	numeric(18,4) 	
	)
	SELECT * FROM @sRtnLst;RETURN;
	*/

	DECLARE @sLineGrpLst AS TABLE
    (
        wLineGrp nvarchar(10)
    );



    SET @sNow = dbo.fnUTC8Now();
    SET @sYearMth = dbo.fnGetNowPeriodYearMonth(10);
	SET @sNoReturnFm = 30;
	SET @sNoReturnTo = 999;
    

	--20170516 R#30577 加上wLineGrp處理
	Declare @sInclude smallint
	IF (@pLineGrp = '')
	BEGIN
		SET @sInclude = 0;
		INSERT INTO @sLineGrpLst
			SELECT DISTINCT wLineGrp FROM mCompanyLineGrp clg WHERE wLineGrp != '' AND clg.wExpireYearMth = ''
	END
	ELSE
	BEGIN
		SET @sInclude = 1;
		INSERT INTO @sLineGrpLst SELECT @pLineGrp
	END


    --;WITH cteExcludeLineGrp AS (
    --	SELECT DISTINCT wLineGrp FROM mCompanyLineGrp clg WHERE wLineGrp != '' AND clg.wExpireYearMth = ''
    --),		 --20170516 R#30577 加上wLineGrp處理
	;WITH cteAllIOUTran AS (
		  SELECT RowID, wAgentCodeIn, wAmount, wTotSetAmt, wAmountHKD, wTotSetAmtHKD, wCreditDay, wDate, wCurDateTime, wCheckOutDateTime, wStatus, wTranType, wBadDebt, wIsVoid FROM dbo.eIOUTran AS eit WITH (NOLOCK)
		  UNION ALL
		  SELECT RowID, wAgentCodeIn, wAmount, wTotSetAmt, wAmountHKD, wTotSetAmtHKD, wCreditDay, wDate, wCurDateTime, wCheckOutDateTime, wStatus, wTranType, wBadDebt, wIsVoid FROM arch.vwIOUTran AS vit WITH (NOLOCK)
	),
	cteAllSpecialIOUTran AS (
		SELECT RowID, wType, wAgentCodeIn, wAmount, wTotSetAmt, wAmountHKD, wTotSetAmtHKD, wCreditDay, wDate, wCurDateTime, wCheckOutDateTime, wStatus, wTranType, wBadDebt, wIsVoid 
		FROM dbo.eSpecialIOUTran AS esit WITH (NOLOCK)
		UNION ALL
		SELECT RowID, wType, wAgentCodeIn, wAmount, wTotSetAmt, wAmountHKD, wTotSetAmtHKD, wCreditDay, wDate, wCurDateTime, wCheckOutDateTime, wStatus, wTranType, wBadDebt, wIsVoid 
		FROM arch.vwSpecialIOUTran AS vsit WITH (NOLOCK)
	),
	cteAllIOU AS (
    	SELECT * FROM
        (
	    	SELECT 
    	    	wMType = 'IOU', wAgentCodeIn, wAmount, wTotSetAmt, wAmountHKD, wTotSetAmtHKD, wCreditDay, wDate, wCurDateTime, wCheckOutDateTime, wStatus, wTranType, wBadDebt
        	FROM
	        	cteAllIOUTran
    	    UNION
	    	SELECT 
    	    	wType, wAgentCodeIn, wAmount, wTotSetAmt, wAmountHKD, wTotSetAmtHKD, wCreditDay, wDate, wCurDateTime, wCheckOutDateTime, wStatus, wTranType, wBadDebt
        	FROM
	        	cteAllSpecialIOUTran WITH (NOLOCK)
        ) AS iou 
        WHERE 
        	wStatus = 'O' AND RIGHT(wTranType, 1) = 'O' AND ISNULL(wBadDebt, 'N') = 'N'
    ), cteIOU AS (
    	SELECT
	    	iou.wAgentCodeIn, 
    	    wAmount = SUM(iou.wAmount - iou.wTotSetAmt), 
        	wAmountHKD = SUM(iou.wAmountHKD - iou.wTotSetAmtHKD), 
	        wOverdueHKD = SUM(CASE WHEN DATEADD(DAY, ISNULL(iou.wCreditDay, 0), iou.wDate) < CAST(@sNow AS DATE) THEN iou.wAmount - iou.wTotSetAmt ELSE 0 END),
    	    wAlmostDueHKD = SUM(
        		CASE WHEN 
            		DATEDIFF(DAY, iou.wDate, CAST(@sNow AS DATE)) >= ISNULL(iou.wCreditDay, 0) - 2 AND
            		DATEDIFF(DAY, iou.wDate, CAST(@sNow AS DATE)) < ISNULL(iou.wCreditDay, 0)
	            THEN iou.wAmount - iou.wTotSetAmt ELSE 0 END
    	    ),
            wLongestDay = MAX(DATEDIFF(DAY, ISNULL(wCheckOutDateTime, wCurDateTime), @sNow) + wCreditDay),
			wDayPassed = MAX(
			CASE WHEN wMType IN ('Y','F')
			THEN  
				DATEDIFF(DAY, ISNULL(wCheckOutDateTime,wCurDateTime), @sNow) - ISNULL(wCreditDay, 0) + 1
			ELSE
				DATEDIFF(DAY, wCurDateTime, @sNow) - ISNULL(wCreditDay, 0) + 1
			END
			)
			
        FROM
        	cteAllIOU iou
        WHERE
        	iou.wStatus = 'O' AND RIGHT(wTranType, 1) = 'O' AND ISNULL(iou.wBadDebt, 'N') = 'N'
        GROUP BY
        	wAgentCodeIn
	    HAVING
    		SUM(iou.wAmount - iou.wTotSetAmt) > 0
    ), cteLatestReturn AS (
    	SELECT
        	wAgentCodeIn, wCurDateTime = MAX(wCurDateTime)
        FROM
        (
	    	SELECT 
    	    	wAgentCodeIn, wCurDateTime = MAX(wCurDateTime)
	        FROM
    	    	cteAllIOUTran iou
	    	WHERE
    	    	wTranType IN ('SR','IR','CIR','PR') AND ISNULL(wIsVoid, 'N') != 'Y'
	        GROUP BY
    	    	wAgentCodeIn
	        UNION
    		SELECT 
        		wAgentCodeIn, wCurDateTime = MAX(wCurDateTime)
	        FROM
    	    	cteAllSpecialIOUTran iou
	    	WHERE
    	    	wTranType IN ('SR','IR','CIR') AND ISNULL(wIsVoid, 'N') != 'Y'
        	GROUP BY
	        	wAgentCodeIn
        ) AS tmp 
        GROUP BY
        	wAgentCodeIn
        	
    ), 
    cteAllIOUPenalty AS 
    (
		SELECT RowID, wAgentCodeIn, wCurPenalty, wTotSettleAmt, wCurPenaltyHKD, wTotSettleAmtHKD, wActionType, wDisable_Current,
		wDisable_Permanent, wStatus
		FROM dbo.eIOUPenalty AS eip WITH (NOLOCK)
		-- UNION ALL
		-- SELECT RowID, wAgentCodeIn, wCurPenalty, wTotSettleAmt, wCurPenaltyHKD, wTotSettleAmtHKD, wActionType, wDisable_Current,
		-- wDisable_Permanent, wStatus
		-- FROM arch.vwIOUPenalty AS vip WITH (NOLOCK)
    ),
    cteIOUPenalty AS (
		SELECT 
        	wAgentCodeIn,
			wIOUPenalty = SUM(ISNULL(ip.wCurPenalty,0)- ISNULL(ip.wTotSettleAmt,0)),
			wIOUPenaltyHKD = SUM(ISNULL(ip.wCurPenaltyHKD,0)- ISNULL(ip.wTotSettleAmtHKD,0))
		FROM 
        	cteAllIOUPenalty ip
		WHERE 
        	ip.wActionType = '' AND ip.wDisable_Current != 1 AND ip.wDisable_Permanent != 1 AND ip.wStatus = 'O'
        GROUP BY
        	wAgentCodeIn
    ), cteAllCreditControlContact AS (
		SELECT RowID, wAgentCodeIn, wCurDateTime, wFollowDateTime, wStatus, wSolution FROM dbo.eCreditControlContact AS eccc WITH (nolock)
		UNION ALL
		SELECT RowID, wAgentCodeIn, wCurDateTime, wFollowDateTime, wStatus, wSolution FROM arch.vwCreditControlContact AS vccc WITH (nolock)
	), cteContact AS (
    	SELECT
        	wAgentCodeIn, wLatestContactDT = MAX(ccc.wCurDateTime), wLatestReminderDt = MAX(ccc.wFollowDateTime)
        FROM
        	cteAllCreditControlContact ccc WITH (NOLOCK)
        WHERE
        	ccc.wStatus = 'A'
        GROUP BY
        	wAgentCodeIn
     
    ), cteLatestContact AS (
    	SELECT
        	ccc.*
        FROM
        	cteAllCreditControlContact ccc WITH (NOLOCK)
        INNER JOIN
        	cteContact fil ON ccc.wAgentCodeIn = fil.wAgentCodeIn AND ccc.wCurDateTime = fil.wLatestContactDT
    ), cteAgentBal AS (
    	SELECT 
        	ab.wAgentCodeIn, wHoldChipAmtHKD = SUM(ab.wHoldChipAmt * CASE WHEN ab.wCurrCode = 'HKD' THEN 1 ELSE cp.wFxRate END)
        FROM
        	mAgentBal ab WITH (NOLOCK) 
        LEFT JOIN
        	mCurrencyPeriod cp WITH (NOLOCK) ON ab.wCurrCode = cp.wCurrCode AND cp.wToCurrCode = 'HKD' AND cp.wYearMth = @sYearMth
        GROUP BY
        	ab.wAgentCodeIn
    ), cteAgentExt AS (
		SELECT TOP 1000000
			ae.wAgentCodeIn
			,DATEDIFF(DAY,wLastOverdueSettleDt,@sNow) AS wLastSettleDay
		FROM
			mAgentExt ae
		ORDER BY 
        	ae.wAgentCodeIn
	),cteAllCreditTran AS (
		SELECT RowID, wAgentCodeIn, wCapitalAmt, wCreditAmt, wMthInterestAmt, wCreditCapitalAmt, wMasterCasinoCreditAmt,
		wCreditDay, wCreateDate, wCurrCode, wStatus 
		FROM dbo.eCreditTran AS ect WITH (nolock)
		-- UNION ALL
		-- SELECT RowID, wAgentCodeIn, wCapitalAmt, wCreditAmt, wMthInterestAmt, wCreditCapitalAmt, wMasterCasinoCreditAmt,
		-- wCreditDay, wCreateDate, wCurrCode, wStatus  
		-- FROM arch.vwCreditTran AS vct WITH (nolock)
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
        	cteAllCreditTran ct
        LEFT JOIN
        	dbo.fnGetCurrList('', 'HKD', '', '', '') cur ON ct.wCurrCode = cur.wCurr
        WHERE
        	ct.wStatus = 'O'
        GROUP BY
        	ct.wAgentCodeIn
    ),
	cteAllCreditControlBookmark AS (
		SELECT RowID, wActive, wAgentCodeIn FROM dbo.eCreditControlBookmark AS ecb WITH (nolock)
		UNION ALL
		SELECT RowID, wActive, wAgentCodeIn FROM arch.vwCreditControlBookmark AS vcb WITH (nolock)
	),
	cteAllCreditControlContactDtl AS (
		SELECT wContactRID, wSeqNo, wLabel, wRefNo FROM dbo.eCreditControlContactDtl AS ecccd WITH (nolock)
		UNION ALL
		SELECT wContactRID, wSeqNo, wLabel, wRefNo FROM arch.vwCreditControlContactDtl AS vcccd WITH (nolock)
	)
    
    SELECT
    	a.wLineGrp, 
        wStatus = CASE 
        			WHEN fail.wContactRID IS NOT NULL THEN N'方案不達標'
                    WHEN re.wContactRID IS NOT NULL THEN N'處置項目中'
                    WHEN ISNULL(lc.wSolution, '') = '' AND DATEDIFF(DAY, ISNULL(rtn.wCurDateTime, '1990-01-01'), @sNow) > 30 THEN N'無方案, 30天內無還款'
                    WHEN ISNULL(lc.wSolution, '') != '' THEN N'有方案'
                    ELSE '--'
        			END,
        
        wBookmark = ISNULL(ccb.wActive, 'N'),
        a.wAgentCode_Display, a.wCName, '*' AS wTel, --a.wTel,  OP#35845 
        iou.wAmountHKD,
        iou.wOverdueHKD,
        iou.wLongestDay,
		wNoReturn = CASE WHEN (ISNULL(@sNoReturnFm,0) <= ISNULL(wLastSettleDay,wDayPassed) AND ISNULL(@sNoReturnTo,0) >= ISNULL(wLastSettleDay,wDayPassed)) THEN 'Y' ELSE 'N' END,
		wCredit = ISNULL(ct.wCapitalAmt, 0) + ISNULL(ct.wCreditAmt, 0) + ISNULL(ct.wMthInterestAmt, 0) + ISNULL(ct.wCreditCapitalAmt, 0) + ISNULL(ct.wMasterCasinoCreditAmt, 0)
    FROM
    	cteIOU iou
    INNER JOIN
    	mAgent a ON iou.wAgentCodeIn = a.wAgentCodeIn
    --LEFT JOIN
    --	cteExcludeLineGrp lg ON a.wLineGrp = lg.wLineGrp
	LEFT JOIN
    	@sLineGrpLst lg ON lg.wLineGrp IN (a.wViewGrp,a.wLineGrp)  --20170516 R#30577 加上wLineGrp處理
    LEFT JOIN
    	cteAllCreditControlBookmark ccb ON a.wAgentCodeIn = ccb.wAgentCodeIn AND ccb.wActive = 'Y'
    LEFT JOIN
    	cteLatestContact lc ON iou.wAgentCodeIn = lc.wAgentCodeIn
    LEFT JOIN
    	(SELECT wContactRID FROM cteAllCreditControlContactDtl WHERE wLabel = 'FAILSOLUTION') AS fail ON lc.RowId = fail.wContactRID
    LEFT JOIN
    	(SELECT wContactRID FROM cteAllCreditControlContactDtl WHERE wLabel = 'REALLOCATE') AS re ON lc.RowId = re.wContactRID
    LEFT JOIN
    	cteLatestReturn rtn ON a.wAgentCodeIn = rtn.wAgentCodeIn
	LEFT JOIN
    	cteAgentExt ae ON iou.wAgentCodeIn = ae.wAgentCodeIn
	LEFT JOIN
    	cteCredit ct ON iou.wAgentCodeIn = ct.wAgentCodeIn
    WHERE
    	--lg.wLineGrp IS NULL
		((@sInclude=0 And lg.wLineGrp is null) or (@sInclude=1 And lg.wLineGrp is not null)) --20170516 R#30577 加上wLineGrp處理
    ORDER BY
    	wStatus, a.wLineGrp, iou.wLongestDay

	

END





GO

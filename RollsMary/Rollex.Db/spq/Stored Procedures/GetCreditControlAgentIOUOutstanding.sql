-- exec  [spq].[GetCreditControlAgentIOUOutstanding] ''
CREATE PROCEDURE [spq].[GetCreditControlAgentIOUOutstanding] (
	@pAgentCodeIn			VARCHAR(14),
    @pIncludeSubsidiary		CHAR(1) = 'N',
    @pOverdueOnly			CHAR(1) = 'N',
    @pPenaltyOnly			CHAR(1) = 'N',
	@pBadDebtOnly			CHAR(1) = 'N', -- Y = 只有壞帳 N = 非壞帳 B = BOTH
    @pPageSize				INT = 20,
    @pPageNum				INT = 1
)
AS
BEGIN
	SET NOCOUNT ON;
    IF @pPageSize = -1 BEGIN
    	SET @pPageSize = 9999999;
    END

    /*
    -- For VS DBML/EDMX
    SELECT
    	RowID			= CAST(0 AS BIGINT),
        wAgentCodeIn	= CAST('' AS VARCHAR(14)),
        wAgentCode		= CAST('' AS NVARCHAR(20)),
		wAgentCode_Display		= CAST('' AS NVARCHAR(50)),
        wAgentCName		= CAST('' AS NVARCHAR(30)),
    	wCompCName		= CAST('' AS NVARCHAR(10)),
		wCageCName		= CAST('' AS NVARCHAR(10)),
    	wCurDateTime	= CAST(GETDATE() AS DATETIME2),
        wRefNo			= CAST('' AS VARCHAR(20)),
        wCustomerRid	= CAST(0 AS	BIGINT), 
        wCurrCode		= CAST('HKD' AS	VARCHAR(3)),
        wMType			= CAST('' AS VARCHAR(10)),
		wTranType		= CAST('' AS VARCHAR(10)),
        wAmount			= CAST(0 AS NUMERIC(18, 4)),
        wAmountHKD		= CAST(0 AS NUMERIC(18, 4)),
        wOutstanding	= CAST(0 AS NUMERIC(18, 4)),
        wOutstandingHKD	= CAST(0 AS NUMERIC(18, 4)),
		wOverdue		= CAST(0 AS NUMERIC(18, 4)), 
        wOverdueHKD		= CAST(0 AS NUMERIC(18, 4)),
        wCustCName		= CAST('' AS NVARCHAR(50)),
        wRemark			= CAST('' AS NVARCHAR(1000)),
        wPenalty		= CAST(0 AS NUMERIC(18, 4)),
        wPenaltyHKD		= CAST(0 AS NUMERIC(18, 4)),
		wCreditDay		= CAST(0 AS INT),
        wDayPassed		= CAST(0 AS INT),
        wLastSettleDate	= CAST(GETDATE() AS DATE),
        wIsAlmostDue	= CAST('N' AS CHAR(1)),
        wIsOverdue		= CAST('N' AS CHAR(1)),
		wBadDebt		= CAST('N' AS CHAR(1)),
        wUpdByCName		= CAST('' AS NVARCHAR(20)),
		wStatus			= CAST('O' AS CHAR(1))
    RETURN;
    */
    
    CREATE TABLE #sRtn (
    	RowID					BIGINT,
        wAgentCodeIn			VARCHAR(14),
        wAgentCode				NVARCHAR(20),
		wAgentCode_Display		NVARCHAR(50),
        wAgentCName				NVARCHAR(30),
    	wCompCName				NVARCHAR(10),
		wCageCName				NVARCHAR(10),
    	wCurDateTime			DATETIME2, 
        wRefNo 					VARCHAR(20), 
        wCustomerRid			BIGINT DEFAULT 0, 
        wCurrCode				CHAR(3), 
        wMType					VARCHAR(10),
		wTranType				VARCHAR(10),
        wAmount					NUMERIC(18, 4) DEFAULT 0,
        wAmountHKD				NUMERIC(18, 4) DEFAULT 0, 
        wOutstanding			NUMERIC(18, 4) DEFAULT 0, 
        wOutstandingHKD			NUMERIC(18, 4) DEFAULT 0,
		wOverdue				NUMERIC(18, 4) DEFAULT 0, 
        wOverdueHKD				NUMERIC(18, 4) DEFAULT 0,
        wCustCName				NVARCHAR(50) DEFAULT '',
        wRemark					NVARCHAR(1000) DEFAULT '',
        wPenalty				NUMERIC(18, 4) DEFAULT 0,
        wPenaltyHKD				NUMERIC(18, 4) DEFAULT 0,
        wCreditDay				INT	DEFAULT 0,
        wDayPassed				INT DEFAULT 0,
        wLastSettleDate			DATE,
        wIsAlmostDue			CHAR(1) DEFAULT 'N',
        wIsOverdue				CHAR(1) DEFAULT 'N',
		wBadDebt				CHAR(1) DEFAULT 'N',
        wUpdByCName				NVARCHAR(20) DEFAULT '',
		wStatus					CHAR(1) DEFAULT 'O'
        --PRIMARY KEY(wMType, RowID)
    )
    
	DECLARE @sAgentFilter TABLE (
    	wAgentCodeIn		VARCHAR(14) PRIMARY KEY NOT NULL
    )
    
    DECLARE @sNow AS DATETIME2
    SET @sNow = dbo.fnUTC8Now();
    
    IF @pIncludeSubsidiary = 'Y' BEGIN
    	-- 直接授信用Only
		WITH cteDirectCredit AS (
			SELECT wAgentCodeIn, wAgentLevel FROM mAgent WHERE wIsDirectCreditAcc = 'Y'
		), cteDirectCreditLevel AS (
		    SELECT 
				al.wAgentCodeIn, wDirectCreditAgentLevel = MAX(dc.wAgentLevel)
			FROM 
				dbo.mAgentLevel al 
			INNER JOIN
				cteDirectCredit dc ON al.wLvlAgentCodeIn = dc.wAgentCodeIn
			WHERE
				al.wExpireYearMth = ''
			GROUP BY 
				al.wAgentCodeIn
		)

		INSERT @sAgentFilter (wAgentCodeIn)
		SELECT
			dcal.wAgentCodeIn--, wLvlDirectCreditAgentCodeIn = al.wLvlAgentCodeIn
		FROM
			cteDirectCreditLevel dcal
		INNER JOIN
			dbo.mAgentLevel al ON al.wAgentCodeIn = dcal.wAgentCodeIn AND al.wAgentLevel = dcal.wDirectCreditAgentLevel
		WHERE
			al.wExpireYearMth = '' AND al.wLvlAgentCodeIn = @pAgentCodeIn

    END
    ELSE
    	INSERT INTO @sAgentFilter(wAgentCodeIn) SELECT @pAgentCodeIn
	
	SELECT 
		fil.wAgentCodeIn
	INTO
		#sAgent  
	FROM 
		mAgentIOU miou
	INNER JOIN
		@sAgentFilter fil ON miou.wAgentCodeIn = fil.wAgentCodeIn 
	WHERE 
		(miou.wCheckOutDateTime IS NOT NULL)
	--AND
	--	(miou.wOverdue = 'Y' OR (DATEDIFF(DAY, ISNULL(miou.wCheckOutDateTime,miou.wCurDateTime), CAST(@sNow AS DATE)) + 1 >= ISNULL(miou.wCreditDay, 0) - 2
	--				AND DATEDIFF(DAY, ISNULL(miou.wCheckOutDateTime,miou.wCurDateTime), CAST(@sNow AS DATE)) + 1 <= ISNULL(miou.wCreditDay, 0)))
	GROUP BY fil.wAgentCodeIn


    INSERT INTO
    	#sRtn(
        	RowID, wAgentCodeIn, wCompCName, wCageCName, wMType, wTranType, wCurDateTime, wRefNo, 
	        wCustomerRid, wCurrCode, wAmount, wAmountHKD, wOutstanding, 
    	    wOutstandingHKD, wOverdue, wOverdueHKD, wCreditDay, wDayPassed, 
			wLastSettleDate, wRemark, wIsAlmostDue, wIsOverdue, wBadDebt,wStatus
        )

    -- IOU 
   SELECT
    	iou.RowID, iou.wAgentCodeIn, c.wCName, cg.wCName,
    	wMType = CASE iou.wIOUType WHEN 'CH' THEN 'CH' ELSE 'IOU' END, iou.wTranType,
    	iou.wCurDateTime, iou.wRefNo, iou.wCustomerRid, iou.wCurrCode, 
		wAmount = iou.wAmount,
		wAmountHKD = iou.wAmountHKD,
		 
		wOutstanding = (iou.wAmount - iou.wTotSetAmt), 		
		wOutstandingHKD = (iou.wAmountHKD - iou.wTotSetAmtHKD),
        
		wOverdue = CASE WHEN DATEADD(DAY, iou.wCreditDay - 1, ISNULL(wCheckOutDateTime, wCurDateTime)) < @sNow THEN  iou.wAmount - iou.wTotSetAmt ELSE 0 END,
		wOverdueHKD = CASE WHEN DATEADD(DAY, iou.wCreditDay - 1 , ISNULL(wCheckOutDateTime, wCurDateTime)) < @sNow THEN  iou.wAmountHKD - iou.wTotSetAmtHKD ELSE 0 END,

        iou.wCreditDay,
        wDayPassed = DATEDIFF(DAY, iou.wCurDateTime, @sNow) + 1,
        iou.wLastSettleDate, iou.wRemark,
        --wIsAlmostDue = CASE WHEN DATEDIFF(DAY, DATEADD(DAY, ISNULL(wCreditDay, 0), iou.wCheckOutDateTime), @sNow) BETWEEN -2 AND 0 THEN 'Y' ELSE 'N' END,
		wIsAlmostDue = CASE WHEN (DATEDIFF(DAY, iou.wCurDateTime, CAST(@sNow AS DATE)) + 1 >= ISNULL(iou.wCreditDay, 0) - 2
						AND DATEDIFF(DAY, iou.wCurDateTime, CAST(@sNow AS DATE)) + 1 <= ISNULL(iou.wCreditDay, 0)) THEN 'Y' ELSE 'N' END,
        wIsOverdue = CASE WHEN DATEADD(DAY, iou.wCreditDay - 1, ISNULL(wCheckOutDateTime, wCurDateTime)) < @sNow THEN 'Y' ELSE 'N' END,
		iou.wBadDebt,
		iou.wStatus
    FROM
    	eIOUTran iou
    INNER JOIN
    	#sAgent fil ON iou.wAgentCodeIn = fil.wAgentCodeIn
    LEFT JOIN
    	mCompany c ON iou.wCompNo = c.wCompNo
	LEFT JOIN
		mCage cg ON cg.wCageCodeIn = iou.wCageCodeIn
    WHERE
    	iou.wTranType IN ('SO','IO','CIO') 
	AND
		(ISNULL(@pBadDebtOnly,'N') = 'B' OR ISNULL(iou.wBadDebt,'N') = ISNULL(@pBadDebtOnly,'N'))
    --AND
    --	iou.wStatus = 'O'
    UNION
    -- Operate / Foreign IOU
    SELECT
    	iou.RowID, iou.wAgentCodeIn, c.wCName, cg.wCName,
    	wMType = CONCAT(iou.wType,'IOU'),iou.wTranType,
    	iou.wCurDateTime, iou.wRefNo, iou.wCustomerRid, iou.wCurrCode, 
		wAmount = iou.wAmount,
		wAmountHKD = iou.wAmountHKD,
		wOutstanding = 
		(iou.wAmount - iou.wTotSetAmt), 
		wOutstandingHKD = (iou.wAmountHKD - iou.wTotSetAmtHKD),


		wOverdue = CASE WHEN DATEADD(DAY, iou.wCreditDay - 1, ISNULL(wCheckOutDateTime,wCurDateTime)) < @sNow AND wCheckOutDateTime IS NOT NULL THEN  iou.wAmount - iou.wTotSetAmt ELSE 0 END,
		wOverdueHKD = CASE WHEN DATEADD(DAY, iou.wCreditDay - 1, ISNULL(wCheckOutDateTime,wCurDateTime)) < @sNow AND wCheckOutDateTime IS NOT NULL THEN  iou.wAmountHKD - iou.wTotSetAmtHKD ELSE 0 END,

        iou.wCreditDay,
        wDayPassed = DATEDIFF(DAY, ISNULL(iou.wCheckOutDateTime,iou.wCurDateTime), @sNow) + 1,
        iou.wLastSettleDate, iou.wRemark,
        --wIsAlmostDue = CASE WHEN DATEDIFF(DAY, DATEADD(DAY, ISNULL(wCreditDay, 0), iou.wCheckOutDateTime), @sNow) BETWEEN -2 AND 0 THEN 'Y' ELSE 'N' END,
		wIsAlmostDue = CASE WHEN (DATEDIFF(DAY, ISNULL(wCheckOutDateTime,wCurDateTime), CAST(@sNow AS DATE)) + 1 >= ISNULL(iou.wCreditDay, 0) - 2
						AND DATEDIFF(DAY, ISNULL(wCheckOutDateTime,wCurDateTime), CAST(@sNow AS DATE)) + 1 < ISNULL(iou.wCreditDay, 0)) THEN 'Y' ELSE 'N' END,
        wIsOverdue = CASE WHEN DATEADD(DAY, iou.wCreditDay - 1, ISNULL(wCheckOutDateTime,wCurDateTime)) < @sNow AND wCheckOutDateTime IS NOT NULL THEN 'Y' ELSE 'N' END,
		iou.wBadDebt,
		iou.wStatus
    FROM
    	eSpecialIOUTran iou
    INNER JOIN
    	#sAgent fil ON iou.wAgentCodeIn = fil.wAgentCodeIn
    LEFT JOIN
    	mCompany c ON iou.wCompNo = c.wCompNo
	LEFT JOIN 
		mCage cg ON cg.wCageCodeIn = iou.wCageCodeIn
    WHERE
    	iou.wTranType IN ('SO','IO','CIO') 
    --AND
    --	iou.wStatus = 'O'
    AND
    	iou.wCheckOutDateTime IS NOT NULL
  	AND
		(ISNULL(@pBadDebtOnly,'N') = 'B' OR ISNULL(iou.wBadDebt,'N') = ISNULL(@pBadDebtOnly,'N'))     
        
	------------------------------------------------------------------------------------------------------------------------------------
	------------------------------------------------------------------------------------------------------------------------------------
	-- Special add empty row to join empty refno in eIOUPenalty ---------------------------------
	;WITH cteEmptyRefNo AS (
		SELECT 
		ip.wAgentCodeIn,wCurrCode,wRefNo,wCompNo, wCageCodeIn,
		wIOUPenalty = SUM(ISNULL(ip.wCurPenalty,0)- ISNULL(ip.wTotSettleAmt,0)),
		wIOUPenaltyHKD = SUM(ISNULL(ip.wCurPenaltyHKD,0)- ISNULL(ip.wTotSettleAmtHKD,0)) 
		FROM dbo.eIOUPenalty ip 
		INNER JOIN
			#sAgent fil
		ON
			ip.wAgentCodeIn = fil.wAgentCodeIn
		WHERE ip.wActionType = '' AND ip.wDisable_Current != 1 AND ip.wDisable_Permanent != 1 AND ip.wStatus = 'O' AND ISNULL(wRefNo,'') = ''
		GROUP BY ip.wAgentCodeIn,wCurrCode,wRefNo,wCompNo, wCageCodeIn
	)

	INSERT INTO #sRtn (RowID,wAgentCodeIn,wAgentCode,wAgentCode_Display
	,wAgentCName,wCompCName, wCageCName,  wCurDateTime,wRefNo,wCustomerRid,wCurrCode
	,wMType,wTranType,wAmount,wAmountHKD,wOutstanding,wOutstandingHKD
	,wOverdue,wOverdueHKD,wCustCName,wRemark,wPenalty,wPenaltyHKD,wCreditDay
	,wDayPassed,wLastSettleDate,wIsAlmostDue,wIsOverdue,wBadDebt,wUpdByCName,wStatus)
	SELECT 0,ern.wAgentCodeIn,ag.wAgentCode,wAgentCode_Display
	,wAgentCName = ag.wCName,wCompCName = mc.wCName, cg.wCName, NULL, '', '', ern.wCurrCode
	,'','',0,0,0,0
	,0,0,'','',ern.wIOUPenalty,ern.wIOUPenaltyHKD,0
	,0,NULL,'N','Y','N',NULL,'O'
	FROM cteEmptyRefNo ern 
	INNER JOIN mAgent ag 
	ON ern.wAgentCodeIn = ag.wAgentCodeIn
	INNER JOIN mCompany mc 
	ON ern.wCompNo = mc.wCompNo
	INNEr JOIN mCage cg
	ON cg.wCageCodeIn = ern.wCageCodeIn
	------------------------------------------------------------------------------------------------------------------------------------
	------------------------------------------------------------------------------------------------------------------------------------

	-- Penalty
    ;WITH cteIOUPenalty AS (
		SELECT 
        	wRefNo,
			wIOUPenalty = SUM(ISNULL(ip.wCurPenalty,0)- ISNULL(ip.wTotSettleAmt,0)),
			wIOUPenaltyHKD = SUM(ISNULL(ip.wCurPenaltyHKD,0)- ISNULL(ip.wTotSettleAmtHKD,0))
		FROM 
        	eIOUPenalty ip 
		INNER JOIN
			#sAgent fil
		ON
			ip.wAgentCodeIn = fil.wAgentCodeIn
		WHERE 
        	ip.wActionType = '' AND ip.wDisable_Current != 1 AND ip.wDisable_Permanent != 1 AND ip.wStatus = 'O'
        GROUP BY
        	wRefNo
    )

	UPDATE
    	rtn
    SET
    	wCustCName = ISNULL(c.wCustCName, ''),
        wPenalty = ISNULL(wIOUPenalty, 0),
        wPenaltyHKD = ISNULL(wIOUPenaltyHKD, 0),
        wAgentCode = a.wAgentCode,
		wAgentCode_Display = a.wAgentCode_Display,
        wAgentCName = a.wCName
    FROM
    	#sRtn rtn
    LEFT JOIN
    	mAgent a ON rtn.wAgentCodeIn = a.wAgentCodeIn
    LEFT JOIN
    	mCustomer c ON rtn.wCustomerRID = c.RowID
    LEFT JOIN
    	cteIOUPenalty ioup ON rtn.wRefNo = ioup.wRefNo
	WHERE rtn.RowID != 0
        		   
	DELETE FROM #sRtn
	WHERE wStatus = 'C' AND wPenaltyHKD = 0

    ;WITH cteResult AS (
    	SELECT * FROM #sRtn
        WHERE
        	(@pOverdueOnly = 'N' OR (wIsOverdue = 'Y' OR wIsAlmostDue = 'Y'))
        AND
        	(@pPenaltyOnly = 'N' OR wPenaltyHKD > 0)
    ), cteCount AS (
    	SELECT wRecordCount = COUNT(*) FROM cteResult
    )
    
    
    SELECT * FROM cteResult, cteCount
    ORDER BY
    	wCurDateTime DESC
	OFFSET @pPageSize * (@pPageNum - 1) ROWS 
	FETCH NEXT @pPageSize ROWS ONLY


	
	IF OBJECT_ID('tempdb..#sAgent') IS NOT NULL
		DROP TABLE #sAgent
	IF OBJECT_ID('tempdb..#sRtn') IS NOT NULL
		DROP TABLE #sRtn
END
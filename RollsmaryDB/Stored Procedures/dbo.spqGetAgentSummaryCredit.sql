SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE  [dbo].[spqGetAgentSummaryCredit] (
	/*
		exec dbo.spqGetAgentSummaryCredit '1000010180', 'N'
		exec dbo.spqGetAgentSummaryCredit 1000048634, 'N', macau
	*/
	/*
	Remark:
		wCreditAmt - 股本M Type
		wCreditCapitalAmt - IOU, 公司U Type
		wCashLoanAmt - 現金M eIOUTran (wIOUType = 'CH')
		wFreezeAmt - 凍結M
		wCreditAmtYellow - 營運M
		wCreditAmtForeign - 海外M
	*/
	@pAgentCodeIn		VARCHAR(14),
    @pIsRealTime		VARCHAR(5), -- N: Normal, R: Real
	@pLocation			VARCHAR(50) = 'macau'
)
AS
BEGIN
	SET NOCOUNT ON;
    
    -- EDMX --------------------------------------------------------------------
    /*
	SELECT 
		wType = CAST('' AS VARCHAR(10)), 
        wAmount = CAST(0 AS NUMERIC(18, 4)),
        wURemark = CAST('' AS VARCHAR(10)), 
        wAmountLine = CAST(0 AS NUMERIC(18, 4)),
		wIOUAmt = CAST(0 AS NUMERIC(18,4)), wIOUExpiredAmt = CAST(0 AS NUMERIC(18,4)), wTotalIOUAmt = CAST(0 AS NUMERIC(18,4)),
	    wIOULineAmt = CAST(0 AS NUMERIC(18,4)), wIOUExpiredLineAmt = CAST(0 AS NUMERIC(18,4)), wTotalIOULineAmt = CAST(0 AS NUMERIC(18,4)),
		-- IOU (欠數)
		wIOULoanAmt = CAST(0 AS NUMERIC(18,4)), wIOULoanExpiredAmt = CAST(0 AS NUMERIC(18,4)), wTotalIOULoanAmt = CAST(0 AS NUMERIC(18,4)),
	    wIOULoanLineAmt = CAST(0 AS NUMERIC(18,4)), wIOULoanExpiredLineAmt = CAST(0 AS NUMERIC(18,4)), wTotalIOULoanLineAmt = CAST(0 AS NUMERIC(18,4)),
		-- IOU (暫存/未取)
		wIOUStoreAmt = CAST(0 AS NUMERIC(18,4)), wIOUStoreLineAmt = CAST(0 AS NUMERIC(18,4)),		
		-- IOU (未結算-Hold Credit)
	    wIOUHoldAmt = CAST(0 AS NUMERIC(18,4)), wIOUHoldLineAmt = CAST(0 AS NUMERIC(18,4)),			
		wBalAmt = CAST(0 AS NUMERIC(18,4))
    RETURN
    */
    ----------------------------------------------------------------------------
   	DECLARE 
    	@sCutOffDate				DATETIME,
        @sShareLevel				INT,
        @sAgentLevel				INT,
        @sRealTimeTotalIOULineAmt 	NUMERIC(18, 4),
        @sRealTimeTotalIOUAmt		NUMERIC(18, 4),
        @sFreezeAmt					NUMERIC(18, 4),
        @sFreezeLineAmt				NUMERIC(18, 4)
		
        
	SET @sCutOffDate = CONVERT(DATE, GETDATE())
    
    SELECT @sShareLevel = a.wShareLevel, @sAgentLevel = a.wAgentLevel FROM mAgent a WHERE wAgentCodeIn = @pAgentCodeIn

	-- SHR_MODE ----------------------------------------------------------------
	DECLARE @sYearMth varchar(6)
	DECLARE @sSHRInterfaceOn VARCHAR(1) = 'N'
    
	Select @sYearMth=max(wYear+wMonth) from mSettlePeriod s
		inner Join (Select Max(wDate) as wDate from eCompShift Where wComplete=0) f
		on f.wDate Between s.wStartDate And s.wEndDate
        	    
	SET @sSHRInterfaceOn = dbo.fnSHRInterfaceOn(@pAgentCodeIn);
    
	SELECT 
    	wAgentCodeIn, wLvlAgentCodeIn, wIsShare, wShareLevel, wGroupHasCapital
    INTO
		#sTmpLevelList
	FROM 
    	dbo.fnGetLevelListWithFilter(NULL, @sYearMth, 'N', 'N', '', @pAgentCodeIn, 0, @sSHRInterfaceOn)
   
    -- END SHR_MODE ------------------------------------------------------------
  
    SELECT
    	@sFreezeLineAmt =SUM((CASE WHEN ct.wTranType = 'CS' THEN 1 ELSE - 1 END) * isnull(ct.wAmountHKD, 0)) 
	FROM 
       	eCapitalTran ct
	LEFT JOIN
		mCompany mc on ct.wCompNo = mc.wCompNo
	WHERE 
    	ct.wType = 'F' and ct.wMType = 'IOU'
	And 
    	ct.wAgentCodeIn IN (SELECT wAgentCodeIn	FROM #sTmpLevelList) 
	And 
    	(@pLocation = '' or mc.wLocation = @pLocation)

	SELECT
    	@sFreezeAmt = SUM((CASE WHEN ct.wTranType = 'CS' THEN 1 ELSE - 1 END) * isnull(ct.wAmountHKD, 0)) 
	FROM 
    	eCapitalTran ct
	Left Join	
		mCompany mc on ct.wCompNo = mc.wCompNo
	WHERE 
    	ct.wType = 'F' and ct.wMType = 'IOU'
	And 
    	ct.wAgentCodeIn = @pAgentCodeIn
	And 
    	(@pLocation = '' or mc.wLocation = @pLocation)
	GROUP BY 
    	ct.wAgentCodeIn
	having 
    	round(sum((CASE WHEN ct.wTranType = 'CS' THEN 1 ELSE - 1 END) * isnull(ct.wAmountHKD, 0)), 6) <> 0			
    
	;WITH cteAgentBal AS (
		SELECT
	    	wAgentCodeIn, wMthInterestAmt = SUM(wMthInterestAmt * ISNULL(cp.wFxRate,1)), wFreezeAmt = @sFreezeAmt
		FROM
	    	mAgentBal ma WITH (NOLOCK)
		 LEFT JOIN
        	(Select * from dbo.fnGetCurrList('', 'HKD', '', '', '')) cp ON ma.wCurrCode = cp.wCurr 
        WHERE
        	wAgentCodeIn = @pAgentCodeIn
	    GROUP BY
	    	wAgentCodeIn
		/* For mac01
			SELECT
	    		wAgentCodeIn, wMthInterestAmt = SUM(wMthInterestAmt), wFreezeAmt = @sFreezeAmt
			FROM
	    		mAgentBal ma WITH (NOLOCK)
			Left Join	
				mCompany mc on ma.wCompNo = mc.wCompNo
			WHERE
        		wAgentCodeIn = @pAgentCodeIn
			And
				(@pLocation = '' or mc.wLocation = @pLocation)
			GROUP BY
	    		wAgentCodeIn
		*/
	), cteAgentCredit AS (
		SELECT ac.wAgentCodeIn,
			   ISNULL(CAST(ac.wCreditAmt AS NUMERIC(18, 4)), 0) AS wCreditAmt,
			   ISNULL(CAST(ac.wCreditAmtYellow AS NUMERIC(18, 4)), 0) AS wCreditAmtYellow,
			   ISNULL(CAST(ac.wCreditAmtForeign AS NUMERIC(18, 4)), 0) AS wCreditAmtForeign,
			   ISNULL(CAST(ac.wCapitalAmt AS NUMERIC(18, 4)), 0) AS wCapitalAmt,
			   ISNULL(CAST(ac.wMasterCasinoCreditAmt AS NUMERIC(18, 4)), 0) AS wMasterCasinoCreditAmt,
			   ISNULL(CAST(ac.wCreditCapitalAmt AS NUMERIC(18, 4)), 0) AS wCreditCapitalAmt,
			   ISNULL(CAST(ab.wMthInterestAmt AS NUMERIC(18, 4)), 0) AS wMthInterestAmt,
			   ISNULL(CAST(ab.wFreezeAmt AS NUMERIC(18, 4)), 0) AS wFreezeAmt,
			   ISNULL(CAST(ac.wCashLoanAmt AS NUMERIC(18, 4)), 0) AS wCashLoanAmt,
			   ac.wURemark
		FROM (
			SELECT a.wAgentCodeIn,
				wCreditAmt = SUM(ISNULL(wCreditAmt, 0) * ISNULL(mcp.wFxRate, 1)),
				wCreditAmtYellow = SUM(ISNULL(wCreditAmtYellow, 0)),
				wCreditAmtForeign = SUM(ISNULL(wCreditAmtForeign, 0)),
				wCapitalAmt = (SUM(ISNULL(wCapitalAmt, 0) * ISNULL(mcp.wFxRate, 1)) + SUM(ISNULL(ct.wForeignCapitalAmt, 0) * ISNULL(mcp.wFxRate, 1))),
				wMasterCasinoCreditAmt = SUM(ISNULL(CAST(wMasterCasinoCreditAmt AS NUMERIC(18, 4)), 0)),
				wCreditCapitalAmt = SUM(ISNULL(CAST(wCreditCapitalAmt AS NUMERIC(18, 4)), 0)),
				wCashLoanAmt = SUM(ISNULL(wCashLoanAmt, 0)),
				wURemark
			FROM mAgent a WITH (NOLOCK)
			LEFT JOIN eCreditTran ct WITH (NOLOCK)
				ON a.wAgentCodeIn = ct.wAgentCodeIn
					AND ct.wStatus = 'O'
			LEFT JOIN (
				SELECT *
				FROM dbo.fnGetCurrList('', 'HKD', '', '', '')
				) mcp
				ON ct.wCurrCode = mcp.wCurr
			WHERE a.wStatus = 'A'
				AND a.wType = 'AGENT'
				AND a.wAgentCodeIn = @pAgentCodeIn
			GROUP BY a.wAgentCodeIn,
				wURemark
			) AS ac
		FULL JOIN cteAgentBal ab
			ON ac.wAgentCodeIn = ab.wAgentCodeIn

	)

	SELECT 
		wType, wAmount, wURemark, 
        wAmountLine = CASE WHEN wType = 'wFreezeAmt' THEN @sFreezeLineAmt ELSE CAST(0 AS NUMERIC(18, 4)) END,
		wIOUAmt = CAST(0 AS NUMERIC(18,4)), wIOUExpiredAmt = CAST(0 AS NUMERIC(18,4)), wTotalIOUAmt = CAST(0 AS NUMERIC(18,4)),
	    wIOULineAmt = CAST(0 AS NUMERIC(18,4)), wIOUExpiredLineAmt = CAST(0 AS NUMERIC(18,4)), wTotalIOULineAmt = CAST(0 AS NUMERIC(18,4)),
		wIOULoanAmt = CAST(0 AS NUMERIC(18,4)), wIOULoanExpiredAmt = CAST(0 AS NUMERIC(18,4)), wTotalIOULoanAmt = CAST(0 AS NUMERIC(18,4)),
	    wIOULoanLineAmt = CAST(0 AS NUMERIC(18,4)), wIOULoanExpiredLineAmt = CAST(0 AS NUMERIC(18,4)), wTotalIOULoanLineAmt = CAST(0 AS NUMERIC(18,4)),
		wIOUStoreAmt = CAST(0 AS NUMERIC(18,4)), wIOUStoreLineAmt = CAST(0 AS NUMERIC(18,4)),
        wIOUHoldAmt = CAST(0 AS NUMERIC(18,4)), wIOUHoldLineAmt = CAST(0 AS NUMERIC(18,4)),
	    wBalAmt = CAST(0 AS NUMERIC(18,4))
	INTO
		#sRtn
	FROM
		cteAgentCredit
	UNPIVOT 
		(wAmount FOR wType IN ([wCapitalAmt], [wMthInterestAmt], [wMasterCasinoCreditAmt], [wCreditAmt], [wCreditCapitalAmt],[wFreezeAmt], [wCreditAmtYellow],[wCreditAmtForeign],[wCashLoanAmt])) pv

	IF @pIsRealTime = 'N' BEGIN
  	-- IOU.wTranType = SO -----------------------------------------------------------------------------	
	;WITH cteIOUSO AS (
	    SELECT
			wTotalIOULineAmt = SUM(isnull(iou.wAmountHKD,0) - isnull(wTotSetAmtHKD,0)),
	    	wTotalIOUAmt = SUM(CASE WHEN iou.wAgentCodeIn = @pAgentCodeIn THEN isnull(iou.wAmountHKD,0) - isnull(wTotSetAmtHKD,0) ELSE 0 END),
	    	wIOUExpiredAmt = SUM(CASE WHEN 
	        					iou.wAgentCodeIn = @pAgentCodeIn AND DATEADD(d, iou.wCreditDay-1, CONVERT(DATE, ISNULL(iou.wCheckOutDateTime,iou.wCurDateTime))) < @sCutOffDate 
	        					THEN isnull(iou.wAmountHKD,0) - isnull(wTotSetAmtHKD,0) ELSE 0 END),
	        wIOUExpiredLineAmt = SUM(CASE WHEN DATEADD(d, iou.wCreditDay-1, CONVERT(DATE, ISNULL(iou.wCheckOutDateTime,iou.wCurDateTime))) < @sCutOffDate THEN isnull(iou.wAmountHKD,0) - isnull(wTotSetAmtHKD,0) ELSE 0 END)
	    FROM 
	    	eIOUTran iou WITH (NOLOCK)
	    INNER JOIN
	    	#sTmpLevelList al ON iou.wAgentCodeIn = al.wAgentCodeIn
	    WHERE
	    	wStatus = 'O'
	    AND
	    	RIGHT(wTranType, 1) = 'O' AND wTranType = 'SO'
        AND
        	wIOUType != 'CH'
    )
    
    UPDATE
    	r
    SET
    	wTotalIOULineAmt = iou.wTotalIOULineAmt,
        wTotalIOUAmt = iou.wTotalIOUAmt,
        wIOUExpiredAmt = iou.wIOUExpiredAmt,
        wIOUExpiredLineAmt = iou.wIOUExpiredLineAmt
    FROM
    	#sRtn r
    INNER JOIN
    	cteIOUSO iou ON 1=1
	WHERE
    	r.wType = 'wCreditAmt'
    -- End IOU.wTranType = SO -----------------------------------------------------------------------------	
  	-- IOU.wTranType != SO -----------------------------------------------------------------------------
  	;WITH cteIOUNOTSO AS (
		SELECT
			wTotalIOULineAmt = SUM(isnull(wAmountHKD,0) - isnull(wTotSetAmtHKD,0)),
	    	wTotalIOUAmt = SUM(CASE WHEN iou.wAgentCodeIn = @pAgentCodeIn THEN isnull(wAmountHKD,0) - isnull(wTotSetAmtHKD,0) ELSE 0 END),
	    	wIOUExpiredAmt = SUM(CASE WHEN 
	        					iou.wAgentCodeIn = @pAgentCodeIn AND DATEADD(d, iou.wCreditDay-1, CONVERT(DATE, ISNULL(iou.wCheckOutDateTime,iou.wCurDateTime))) < @sCutOffDate 
	        					THEN isnull(wAmountHKD,0) - isnull(wTotSetAmtHKD,0) ELSE 0 END),
	        wIOUExpiredLineAmt = SUM(CASE WHEN DATEADD(d, iou.wCreditDay-1, CONVERT(DATE, ISNULL(iou.wCheckOutDateTime,iou.wCurDateTime))) < @sCutOffDate THEN isnull(wAmountHKD,0) - isnull(wTotSetAmtHKD,0) ELSE 0 END)
	    FROM
	    	eIOUTran iou WITH (NOLOCK)
	    INNER JOIN
	    	#sTmpLevelList al ON iou.wAgentCodeIn = al.wAgentCodeIn
	    WHERE
	    	wStatus = 'O'
	    AND
	    	(@sSHRInterfaceOn = 'Y' OR al.wShareLevel = @sShareLevel OR al.wGroupHasCapital = 0)
	    AND
	    	RIGHT(wTranType, 1) = 'O' AND wTranType != 'SO'
        AND
        	wIOUType != 'CH'
	)
    UPDATE
    	r
    SET
    	wTotalIOULineAmt = iou.wTotalIOULineAmt,
        wTotalIOUAmt = iou.wTotalIOUAmt,
        wIOUExpiredAmt = iou.wIOUExpiredAmt,
        wIOUExpiredLineAmt = iou.wIOUExpiredLineAmt
    FROM
    	#sRtn r
    INNER JOIN
    	cteIOUNOTSO iou ON 1=1
	WHERE
    	r.wType = 'wCreditCapitalAmt'
    -- End IOU.wTranType != SO -----------------------------------------------------------------------------
    -- CASH IOU TRAN -----------------------------------------------------------------------
  	;WITH cteCashIOU AS (
		SELECT
			wTotalIOULineAmt = SUM(isnull(wAmountHKD,0) - isnull(wTotSetAmtHKD,0)),
	    	wTotalIOUAmt = SUM(CASE WHEN iou.wAgentCodeIn = @pAgentCodeIn THEN isnull(wAmountHKD,0) - isnull(wTotSetAmtHKD,0) ELSE 0 END),
	    	wIOUExpiredAmt = SUM(CASE WHEN 
	        					iou.wAgentCodeIn = @pAgentCodeIn AND DATEADD(d, iou.wCreditDay-1, CONVERT(DATE, ISNULL(iou.wCheckOutDateTime,iou.wCurDateTime))) < @sCutOffDate 
	        					THEN isnull(wAmountHKD,0) - isnull(wTotSetAmtHKD,0) ELSE 0 END),
	        wIOUExpiredLineAmt = SUM(CASE WHEN DATEADD(d, iou.wCreditDay-1, CONVERT(DATE, ISNULL(iou.wCheckOutDateTime,iou.wCurDateTime))) < @sCutOffDate THEN isnull(wAmountHKD,0) - isnull(wTotSetAmtHKD,0) ELSE 0 END)
	    FROM
	    	eIOUTran iou WITH (NOLOCK)
	    INNER JOIN
	    	#sTmpLevelList al ON iou.wAgentCodeIn = al.wAgentCodeIn
	    WHERE
	    	wStatus = 'O'
--	    AND
--	    	(@sSHRInterfaceOn = 'Y' OR al.wEffectiveShareLevel = @sShareLevel)
	    AND
	    	RIGHT(wTranType, 1) = 'O'
        AND
        	wIOUType = 'CH'
	)
    
    UPDATE
    	r
    SET
    	wTotalIOULineAmt = iou.wTotalIOULineAmt,
        wTotalIOUAmt = iou.wTotalIOUAmt,
        wIOUExpiredAmt = iou.wIOUExpiredAmt,
        wIOUExpiredLineAmt = iou.wIOUExpiredLineAmt
    FROM
    	#sRtn r
    INNER JOIN
    	cteCashIOU iou ON 1=1
	WHERE
    	r.wType = 'wCashLoanAmt'
    END
    -- END Cash IOU -------------------------------------------------------------------------
    ELSE BEGIN
    	EXEC dbo.spqGetAgentSummaryRealtimeCredit @pAgentCodeIn, @sRealTimeTotalIOUAmt OUTPUT, @sRealTimeTotalIOULineAmt OUTPUT

    	UPDATE
    		#sRtn
    	SET
    		wTotalIOULineAmt = @sRealTimeTotalIOULineAmt,
	        wTotalIOUAmt = @sRealTimeTotalIOUAmt,
    	    wIOUExpiredAmt = 0,
        	wIOUExpiredLineAmt = 0
		WHERE
    		wType = 'wCreditCapitalAmt'
    END
    -- Special IOU Tran -----------------------------------------------------------------------------
    ;WITH cteSIOU AS (
	    SELECT
	    	wType,
			wTotalIOUAmt = SUM(CASE WHEN iou.wAgentCodeIn = @pAgentCodeIn THEN isnull(wAmountHKD,0) - isnull(wTotSetAmtHKD,0) ELSE 0 END),
			wTotalIOULineAmt = SUM(isnull(wAmountHKD,0) - isnull(wTotSetAmtHKD,0)),	    	
	    	wIOUExpiredAmt = SUM(CASE WHEN 
	        					iou.wAgentCodeIn = @pAgentCodeIn AND DATEADD(d, iou.wCreditDay-1, CONVERT(DATE, ISNULL(iou.wCheckOutDateTime, GETDATE()))) < @sCutOffDate 
	        					THEN isnull(wAmountHKD,0) - isnull(wTotSetAmtHKD,0) ELSE 0 END),
	        wIOUExpiredLineAmt = SUM(CASE WHEN DATEADD(d, iou.wCreditDay-1, CONVERT(DATE, ISNULL(iou.wCheckOutDateTime, GETDATE()))) < @sCutOffDate 
								THEN isnull(wAmountHKD,0) - isnull(wTotSetAmtHKD,0) ELSE 0 END),
			----
			wTotalIOULoanAmt = SUM(CASE WHEN iou.wAgentCodeIn = @pAgentCodeIn AND iou.wCheckOutDateTime IS NOT NULL AND wTranType IN ('IO','SO','CIO') 
									THEN isnull(wAmountHKD,0) - isnull(wTotSetAmtHKD,0) ELSE 0 END),
			wTotalIOULoanLineAmt = SUM(CASE WHEN iou.wCheckOutDateTime IS NOT NULL AND wTranType IN ('IO','SO','CIO') THEN isnull(wAmountHKD,0) - isnull(wTotSetAmtHKD,0) ELSE 0 END),	    	
	    	wIOULoanExpiredAmt = SUM(CASE WHEN iou.wAgentCodeIn = @pAgentCodeIn AND iou.wCheckOutDateTime IS NOT NULL AND wTranType IN ('IO','SO','CIO')
	        						AND DATEADD(d, iou.wCreditDay-1, CONVERT(DATE, ISNULL(iou.wCheckOutDateTime, GETDATE()))) < @sCutOffDate 
	        					THEN isnull(wAmountHKD,0) - isnull(wTotSetAmtHKD,0) ELSE 0 END),
	        wIOULoanExpiredLineAmt = SUM(CASE WHEN iou.wCheckOutDateTime IS NOT NULL AND wTranType IN ('IO','SO','CIO')
									AND DATEADD(d, iou.wCreditDay-1, CONVERT(DATE, ISNULL(iou.wCheckOutDateTime, GETDATE()))) < @sCutOffDate 
									THEN isnull(wAmountHKD,0) - isnull(wTotSetAmtHKD,0) ELSE 0 END),
			---- 暫存/未取
			wIOUStoreAmt = SUM(CASE WHEN iou.wAgentCodeIn = @pAgentCodeIn AND wTranType NOT IN ('IO','SO','CIO') THEN isnull(wAmountHKD,0) - isnull(wTotSetAmtHKD,0) ELSE 0 END) * -1,
			wIOUStoreLineAmt = SUM(CASE WHEN wTranType NOT IN ('IO','SO','CIO') THEN isnull(wAmountHKD,0) - isnull(wTotSetAmtHKD,0) ELSE 0 END) * -1,
			---- 未結算
	    	wIOUHoldAmt = SUM(CASE WHEN iou.wAgentCodeIn = @pAgentCodeIn AND iou.wCheckOutDateTime IS NULL AND wTranType IN ('IO','SO','CIO') THEN isnull(wAmountHKD,0) - isnull(wTotSetAmtHKD,0) ELSE 0 END),
			wIOUHoldLineAmt = SUM(CASE WHEN iou.wCheckOutDateTime IS NULL AND wTranType IN ('IO','SO','CIO') THEN isnull(wAmountHKD,0) - isnull(wTotSetAmtHKD,0) ELSE 0 END)
	    FROM
	    	eSpecialIOUTran iou WITH (NOLOCK)
	    INNER JOIN
	    	#sTmpLevelList al ON iou.wAgentCodeIn = al.wAgentCodeIn
	    WHERE
	    	RIGHT(wTranType, 1) = 'O'
	    AND
	    	wStatus = 'O'
	    AND
	    	(@sSHRInterfaceOn = 'Y' OR al.wShareLevel = @sShareLevel OR al.wGroupHasCapital = 0)
        AND
        	wType != 'C'
	    GROUP BY
	    	wType
    )
    
    UPDATE
    	r
    SET
    	wTotalIOULineAmt = iou.wTotalIOULineAmt,
        wTotalIOUAmt = iou.wTotalIOUAmt,
        wIOUExpiredAmt = iou.wIOUExpiredAmt,
        wIOUExpiredLineAmt = iou.wIOUExpiredLineAmt,	
		--
		wTotalIOULoanAmt = iou.wTotalIOULoanAmt,
        wTotalIOULoanLineAmt = iou.wTotalIOULoanLineAmt,
		wIOULoanExpiredAmt = iou.wIOULoanExpiredAmt,
        wIOULoanExpiredLineAmt = iou.wIOULoanExpiredLineAmt,
		--
		wIOUStoreAmt = iou.wIOUStoreAmt,
        wIOUStoreLineAmt = iou.wIOUStoreLineAmt,
        wIOUHoldAmt = iou.wIOUHoldAmt,
        wIOUHoldLineAmt = iou.wIOUHoldLineAmt
    FROM
    	#sRtn r
    INNER JOIN
    	cteSIOU iou ON CASE r.wType WHEN 'wCreditAmtYellow' THEN 'Y' WHEN 'wCreditAmtForeign' THEN 'F' ELSE 'C' END = iou.wType
	WHERE
    	r.wType IN ('wCreditAmtYellow','wCreditAmtForeign','wCashLoanAmt')
    -- End Special IOU Tran -----------------------------------------------------------------------------
    
    IF @sSHRInterfaceOn = 'Y' BEGIN
    	WITH cteGrp AS (
			SELECT
		    	wTotalIOULineAmt = SUM(wTotalIOULineAmt),
    	    	wTotalIOUAmt = SUM(wTotalIOUAmt),
        		wIOUExpiredAmt = SUM(wIOUExpiredAmt),
		        wIOUExpiredLineAmt = SUM(wIOUExpiredLineAmt)
	        FROM
            	#sRtn
            WHERE
            	wType IN ('wCashLoanAmt', 'wCreditAmtYellow', 'wCreditAmtForeign')
        )
        
    	UPDATE
        	fm
        SET
	    	wTotalIOULineAmt = fm.wTotalIOULineAmt + grp.wTotalIOULineAmt,
    	    wTotalIOUAmt = fm.wTotalIOUAmt + grp.wTotalIOUAmt,
        	wIOUExpiredAmt = fm.wIOUExpiredAmt + grp.wIOUExpiredAmt,
	        wIOUExpiredLineAmt = fm.wIOUExpiredLineAmt + grp.wIOUExpiredLineAmt
        FROM
        	#sRtn fm
        INNER JOIN
        	cteGrp grp ON 1=1
        WHERE
        	fm.wType = 'wCreditAmt'
            
    	UPDATE
        	#sRtn
        SET
	    	wTotalIOULineAmt = 0,
    	    wTotalIOUAmt = 0,
        	wIOUExpiredAmt = 0,
	        wIOUExpiredLineAmt = 0
        WHERE
        	wType IN ('wCashLoanAmt', 'wCreditAmtYellow', 'wCreditAmtForeign')
    END
    
    UPDATE
    	#sRtn
    SET
    	wIOUAmt = wTotalIOUAmt - wIOUExpiredAmt,
        wIOULineAmt = wTotalIOULineAmt - wIOUExpiredLineAmt,
		wIOULoanAmt = wTotalIOULoanAmt - wIOULoanExpiredAmt,
        wIOULoanLineAmt = wTotalIOULoanLineAmt - wIOULoanExpiredLineAmt,
        wBalAmt = isnull(wAmount,0) - isnull(wTotalIOULineAmt,0) 
    
	SELECT 
		wType, 
        wAmount = ISNULL(wAmount, 0),
        wURemark, 
        wAmountLine = ISNULL(wAmountLine, 0),
		wIOUAmt = ISNULL(wIOUAmt, 0), wIOUExpiredAmt =  ISNULL(wIOUExpiredAmt, 0), wTotalIOUAmt = ISNULL(wTotalIOUAmt, 0),
	    wIOULineAmt = ISNULL(wIOULineAmt, 0), wIOUExpiredLineAmt = ISNULL(wIOUExpiredLineAmt, 0), wTotalIOULineAmt = ISNULL(wTotalIOULineAmt, 0),
		wIOULoanAmt = ISNULL(wIOULoanAmt, 0), wIOULoanExpiredAmt =  ISNULL(wIOULoanExpiredAmt, 0), wTotalIOULoanAmt = ISNULL(wTotalIOULoanAmt, 0),
	    wIOULoanLineAmt = ISNULL(wIOULoanLineAmt, 0), wIOULoanExpiredLineAmt = ISNULL(wIOULoanExpiredLineAmt, 0), wTotalIOULoanLineAmt = ISNULL(wTotalIOULoanLineAmt, 0),		
		wIOUStoreAmt = ISNULL(wIOUStoreAmt, 0), wIOUStoreLineAmt = ISNULL(wIOUStoreLineAmt, 0),
        wIOUHoldAmt = ISNULL(wIOUHoldAmt, 0), wIOUHoldLineAmt = ISNULL(wIOUHoldLineAmt, 0),
	    wBalAmt = ISNULL(wBalAmt, 0) 
    FROM #sRtn 
	DROP TABLE #sRtn
END





GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[UO_GetSpecialIOUSummary]
(   -- 營運, 海外
    /*
		exec apiGet.UO_GetSpecialIOUSummary '1000010180', 'A','2014-08-01', 0, 'Y', '', '', ''
		exec apiGet.UO_GetSpecialIOUSummary '1000010180', 'A','2013-08-01', 0, 'F', '', '', ''
	*/
	@pAgentCodeIn varchar(14),
	@pMode AS	 		VARCHAR(1), -- A for All 個人及下線,P for Person 個人,S for Subordinate 下線
   	@pDateTime AS		DATETIME2 = '0001-01-01 00:00:00',
    @pCompNo AS			INT = 0,	-- 0 for All
	@pCageCodeIn		VARCHAR(14) = '', -- '' for All
	@pType as			varchar(1),	-- Y -營運, F-海外
	@pCurrCode varchar(3), -- '' for all
	@pLocationGrp varchar(15) -- '' for all
)	
AS
BEGIN
	SET NOCOUNT ON;	
    SET @pDateTime = ISNULL(@pDateTime,'0001-01-01 00:00:00')
	
   -- dtml
	--DECLARE @sRtnLst AS TABLE (
	--	wAgentCName  NVARCHAR(50),
	--	wAgentCode   NVARCHAR(20)  NOT NULL,
	--	wAgentCodeIn VARCHAR(14)   NOT NULL,
	--	wAmount      NUMERIC(18, 4),
	--	wPenaltyAmt  NUMERIC(18, 4),
	--	wIsOverDue   INT
	--);
	--SELECT *
	--FROM @sRtnLst;
	--RETURN;

    --------------------------------------------------------------------------
    DECLARE @sAgentCode nvarchar(20) ,
			@sType NVARCHAR(10)
	 SELECT @sAgentCode =  ma.wAgentCode,@sType = ma.wType FROM dbo.mAgent ma WHERE ma.wAgentCodeIn = @pAgentCodeIn
	 IF (@sType != 'AGENT') BEGIN
		SELECT @pAgentCodeIn = wAgentCodeIn FROM dbo.mAgent ma WHERE ma.wAgentCode = @sAgentCode AND ma.wType = 'AGENT' AND ma.wStatus = 'A'
	 END

	DECLARE
    	@sYearMth varchar(6)
        
    IF (@pDateTime = '0001-01-01 00:00:00')
        SELECT TOP 1 @sYearMth = (wYear + wMonth) FROM mSettlePeriod WHERE @pDateTime BETWEEN wStartDateTime AND wEndDateTime
    ELSE 
	    SELECT TOP 1 @sYearMth = (wYear + wMonth) FROM mSettlePeriod WHERE GETDATE() BETWEEN wStartDateTime AND wEndDateTime
    
	CREATE TABLE #sIncludeAgentCodeIn (
		wAgentCodeIn varchar(14)
        PRIMARY KEY (wAgentCodeIn)
	)
    
    -- Includsive AgentCodeIn ----------------------------------
	IF (@pMode = 'P') BEGIN
    	INSERT INTO #sIncludeAgentCodeIn SELECT @pAgentCodeIn
    END
    ELSE BEGIN
    	INSERT INTO
        	#sIncludeAgentCodeIn
        SELECT 
        	wAgentCodein 
        FROM 
        	mAgentLevel  
		WHERE 
        	wLvlAgentCodeIn = @pAgentCodeIn 
		AND 
        	(wExpireYearMth = '' OR (wExpireYearMth >= @sYearMth and wEffectYearMth <= @sYearMth ))
        AND
        	wAgentCodeIn != @pAgentCodeIn
	    GROUP BY
        	wAgentCodein
    END
    
	IF (@pMode = 'A') BEGIN
    	INSERT INTO #sIncludeAgentCodeIn SELECT @pAgentCodeIn
    END

--	SELECT * FROM #sIncludeAgentCodeIn where wAgentCodeIn='1000031210'
--	RETURN

    -- RESULT SET ----------------------------------------------
    -- Latest Date ---------------------------------------------
	IF @pDateTime = '0001-01-01 00:00:00' BEGIN
		;WITH cteIOU AS (
			SELECT
				wAgentCodeIn, SUM( case when (@pCurrCode = '' or @pCurrCode = 'HKD') then wAmountHKD - iou.wTotSetAmtHKD else wAmount - iou.wTotSetAmt end) AS wOutstandingAmt,
                SUM(CASE WHEN DATEDIFF(DAY, iou.wCurDateTime, GETDATE()) > ISNULL(iou.wCreditDay, 0) THEN 1 ELSE 0 END) AS wIsOverDue,
                wCurDateTime = MAX(iou.wCurDateTime)
			FROM 
				eSpecialIOUTran iou
			WHERE
        		(@pCompNo=0 OR iou.wCompNo = @pCompNo)
			AND
				(@pCageCodeIn = '' OR iou.wCageCodeIn = @pCageCodeIn)
            AND
            	wCheckOutDateTime IS NOT NULL
			AND
				iou.wStatus = 'O'
			AND
				RIGHT(wTranType, 1) = 'O'
			And
				iou.wType = @pType
			And 
				(iou.wCurrCode = @pCurrCode or @pCurrCode = '')
			GROUP BY
				iou.wAgentCodeIn
        ), ctePenalty AS (
			SELECT
				'' as wAgentCodeIn, 0 AS wPenaltyAmt			
		)
        
		SELECT
	    	a.wCName AS wAgentCName, a.wAgentCode, a.wAgentCodeIn,
            SUM(iou.wIsOverDue) AS wIsOverDue,
			SUM(iou.wOutstandingAmt) AS wAmount,
            CAST(SUM(iouP.wPenaltyAmt) AS NUMERIC(18,4)) AS wPenaltyAmt
		FROM
        	#sIncludeAgentCodeIn fil
		INNER JOIN
			mAgent a ON a.wAgentCodeIn = fil.wAgentCodeIn
        LEFT JOIN
			cteIOU iou ON iou.wAgentCodeIn = fil.wAgentCodeIn
		LEFT JOIN
        	ctePenalty iouP ON iouP.wAgentCodeIn = fil.wAgentCodeIn
		WHERE
        	(iou.wAgentCodeIn IS NOT NULL OR iouP.wAgentCodeIn IS NOT NULL)
		GROUP BY
			a.wCName, a.wAgentCode, a.wAgentCodeIn, a.wSort1 ,a.wSort2, a.wSort3, iou.wCurDatetime
		ORDER BY
			iou.wCurDateTime DESC, a.wSort1 ,a.wSort2, a.wSort3
    END
    ELSE BEGIN
    -- Back Date -----------------------------------------------
     	;WITH cteBackDayOutstanding AS
        (
        	SELECT 
            	iou.wAgentCodeIn, iou.wRefNo
            FROM 
            	eSpecialIOUTran iou 
	        INNER JOIN
    	    	#sIncludeAgentCodeIn fil ON iou.wAgentCodeIn = fil.wAgentCodeIn
            WHERE 
    	     	RIGHT(wTranType, 1) = 'O'
			And
				iou.wType = @pType
            AND
            	iou.wCheckOutDateTime IS NOT NULL
            AND
            	(
            		iou.wStatus = 'O'
                OR 
                	(iou.wStatus='C' AND iou.wLastSettleDate >= @pDateTime)
                )
	        AND
            	iou.wCurDateTime <= @pDateTime
            AND
    	    	(@pCompNo=0 OR iou.wCompNo = @pCompNo)
			AND
				(@pCageCodeIn = '' OR iou.wCageCodeIn = @pCageCodeIn)
			AND 
				(iou.wCurrCode = @pCurrCode or @pCurrCode = '')
            GROUP BY 
            	iou.wAgentCodeIn, iou.wRefNo
        )
		, cteBackDayTotSetAmt AS (
			SELECT
				iou.wAgentCodeIn, 
                SUM(CASE WHEN RIGHT(wTranType, 1) = 'O' THEN 1 ELSE -1 END * 
					case when (@pCurrCode = '' or @pCurrCode = 'HKD') then wAmountHKD else wAmount end) AS wAmount,
	            SUM(CASE WHEN RIGHT(wTranType, 1) = 'O' AND DATEDIFF(DAY, iou.wCurDateTime, @pDateTime) > ISNULL(iou.wCreditDay, 0) THEN 1 ELSE 0 END) AS wIsOverDue,
                MAX(iou.wCurDateTime) AS wCurDatetime 
		    FROM
    			eSpecialIOUTran iou
	        INNER JOIN
    	    	#sIncludeAgentCodeIn fil ON iou.wAgentCodeIn = fil.wAgentCodeIn
        	INNER JOIN
	        	cteBackDayOutstanding bdo ON bdo.wAgentCodeIn = iou.wAgentCodeIn AND bdo.wRefNo = iou.wRefNo
		    WHERE
	         	wCurDateTime <= @pDateTime
            AND
            	iou.wCheckOutDateTime IS NOT NULL
	        AND
    	    	(@pCompNo=0 OR iou.wCompNo = @pCompNo)
			AND
				(@pCageCodeIn = '' OR iou.wCageCodeIn = @pCageCodeIn)
			And
				iou.wType = @pType
			And 
				(iou.wCurrCode = @pCurrCode or @pCurrCode = '')
            GROUP BY
            	iou.wAgentCodeIn
            HAVING
            	SUM(CASE WHEN RIGHT(wTranType, 1) = 'O' THEN 1 ELSE -1 END * wAmount) > 0
				
       ), cteBackDayPenalty AS (
			SELECT 
            	'' as wAgentCodeIn, 0 as wPenaltyAmt             
		), cteBackDayPenaltyReturn AS (
        	SELECT 
            	'' as wAgentCodeIn, 0 as wPenaltySettleAmt
        )

		--SELECT * FROM cteBackDayTotSetAmt
        --RETURN;
      
		SELECT
	    	a.wCName AS wAgentCName, a.wAgentCode, a.wAgentCodeIn,
			ISNULL(bdout.wAmount,0) AS wAmount,
            CAST(ISNULL(ISNULL(iouP.wPenaltyAmt,0) - ISNULL(iouPD.wPenaltySettleAmt,0),0) AS NUMERIC(18,4)) AS wPenaltyAmt,
            ISNULL(bdout.wIsOverDue,0) AS wIsOverDue
		FROM
	        mAgent a
		INNER JOIN
   	    	#sIncludeAgentCodeIn fil ON a.wAgentCodeIn = fil.wAgentCodeIn
		LEFT JOIN
         	cteBackDayTotSetAmt bdout ON bdout.wAgentCodeIn = a.wAgentCodeIn
		LEFT JOIN
        	cteBackDayPenalty iouP ON iouP.wAgentCodeIn = fil.wAgentCodeIn
        LEFT JOIN
        	cteBackDayPenaltyReturn iouPD ON iouPD.wAgentCodeIn = fil.wAgentCodeIn
        WHERE
	        bdout.wAmount IS NOT NULL
        OR 
        	iouP.wPenaltyAmt IS NOT NULL
		ORDER BY
			ISNULL(bdout.wCurDatetime, GETDATE()) DESC, a.wSort1 ,a.wSort2, a.wSort3
    END

	IF OBJECT_ID('tempdb..#sIncludeAgentCodeIn') IS NOT NULL
		DROP TABLE #sIncludeAgentCodeIn
END




GO
GRANT EXECUTE ON  [apiGet].[UO_GetSpecialIOUSummary] TO [ITUserSU]
GO

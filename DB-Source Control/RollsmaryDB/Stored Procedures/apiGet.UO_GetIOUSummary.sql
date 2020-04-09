SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[UO_GetIOUSummary]
(   -- account_A1
    -- exec apiGet.UO_GetIOUSummary '1000010180', 'A','2013-04-09',0, '', '', ''
	-- exec apiGet.UO_GetIOUSummary '1000031235', 'A','2014-10-28', 0, '', '', ''
	@pAgentCodeIn varchar(14),
	@pMode AS	 		VARCHAR(1), --A for All 個人及下線,P for Person 個人,S for Subordinate 下線
   	@pDateTime AS		DATETIME2 = '0001-01-01 00:00:00',
    @pCompNo AS			INT = 0, -- 0 for All
	@pCageCodeIn AS		VARCHAR(14) = '', -- '' for All
	@pCurrCode varchar(3) = '',
	@pLocationGrp varchar(15) -- '' for all
)
AS
BEGIN
	SET NOCOUNT ON;	
    SET @pDateTime = ISNULL(@pDateTime,'0001-01-01 00:00:00')
	
    
    --------------------------------------------------------------------------
	-- dtml
	--DECLARE @sRtnLst AS TABLE (
	--	wAgentCName  NVARCHAR(50),
	--	wAgentCode   NVARCHAR(20)  NOT NULL,
	--	wAgentCodeIn VARCHAR(14)   NOT NULL,
	--	wAmount      NUMERIC(18, 4),
	--	wPenaltyAmt  NUMERIC(18, 4),
	--	wIsOverDue   INT,
	--	wCurDatetime DATETIME2(7)
	--);
	--SELECT *
	--FROM @sRtnLst;
	--RETURN;
	

    DECLARE @sAgentCode nvarchar(20) ,
			@sType VARCHAR(10)
	SELECT @sAgentCode =  ma.wAgentCode,@sType = ma.wType FROM dbo.mAgent ma with (nolock) WHERE ma.wAgentCodeIn = @pAgentCodeIn
	 IF (@sType != 'AGENT') BEGIN
		SELECT @pAgentCodeIn = wAgentCodeIn FROM dbo.mAgent ma  with (nolock) WHERE ma.wAgentCode = @sAgentCode AND ma.wType = 'AGENT' AND ma.wStatus = 'A'
	 END
	DECLARE
    	@sYearMth varchar(6)
        
    IF (@pDateTime = '0001-01-01 00:00:00')
        SELECT TOP 1 @sYearMth = (wYear + wMonth) FROM mSettlePeriod with (nolock) WHERE @pDateTime BETWEEN wStartDateTime AND wEndDateTime
    ELSE 
	    SELECT TOP 1 @sYearMth = (wYear + wMonth) FROM mSettlePeriod with (nolock) WHERE GETDATE() BETWEEN wStartDateTime AND wEndDateTime
    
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
        	mAgentLevel WITH (NOLOCK) 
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
	IF ISNULL(@pDateTime, '0001-01-01') = '0001-01-01 00:00:00' BEGIN
		;WITH cteIOU AS (
			SELECT
				wAgentCodeIn, 
				SUM(
					case when (@pCurrCode = '' or @pCurrCode = 'HKD') then
						wAmountHKD - iou.wTotSetAmtHKD
					else
						wAmount - iou.wTotSetAmt
					end) AS wOutstandingAmt,
                SUM(CASE WHEN DATEDIFF(DAY, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime), GETDATE()) > ISNULL(iou.wCreditDay, 0) THEN 1 ELSE 0 END) AS wIsOverDue,
                wCurDateTime = MAX(ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)) 
			FROM 
				eIOUTran iou WITH (NOLOCK)
			WHERE
        		(@pCompNo=0 OR iou.wCompNo = @pCompNo)
			AND 
				(@pCageCodeIn = '' OR iou.wCageCodeIn = @pCageCodeIn)
			AND
				iou.wStatus = 'O'
			AND
				RIGHT(iou.wTranType, 1) = 'O'
			AND 
				(@pCurrCode = '' OR iou.wCurrCode = @pCurrCode)
			GROUP BY
				iou.wAgentCodeIn
        ), ctePenalty AS (
			SELECT
				wAgentCodeIn, 
				SUM(
					case when (@pCurrCode = '' or @pCurrCode = 'HKD') then
						wCurPenaltyHKD - wTotSettleAmtHKD
					else
						wCurPenalty - wTotSettleAmt
					end) AS wPenaltyAmt
			FROM 
				eIOUPenalty iouP WITH (NOLOCK)
			WHERE
        		(@pCompNo=0 OR wCompNo = @pCompNo)
			AND 
				(@pCageCodeIn = '' OR iouP.wCageCodeIn = @pCageCodeIn)
			AND
				iouP.wStatus = 'O'
            AND
            	iouP.wDisable_Current = 0
            AND
            	iouP.wDisable_Permanent = 0
			AND
				iouP.wActionType=''
			AND 
				iouP.wMType = 'IOU'
			AND 
				(@pCurrCode = '' OR iouP.wCurrCode = @pCurrCode)
			GROUP BY
				iouP.wAgentCodeIn
		)
        
		SELECT
	    	a.wCName AS wAgentCName, a.wAgentCode, a.wAgentCodeIn,
            SUM(iou.wIsOverDue) AS wIsOverDue,
			SUM(iou.wOutstandingAmt) AS wAmount,
            CAST(SUM(iouP.wPenaltyAmt) AS NUMERIC(18,4)) AS wPenaltyAmt
		FROM
        	#sIncludeAgentCodeIn fil
		INNER JOIN
			mAgent a WITH (NOLOCK) ON a.wAgentCodeIn = fil.wAgentCodeIn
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
            	eIOUTran iou WITH (NOLOCK) 
	        INNER JOIN
    	    	#sIncludeAgentCodeIn fil ON iou.wAgentCodeIn = fil.wAgentCodeIn
            WHERE 
    	     	RIGHT(wTranType, 1) = 'O'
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
				(@pCurrCode = '' OR iou.wCurrCode = @pCurrCode)
            GROUP BY 
            	iou.wAgentCodeIn, iou.wRefNo
        ), cteBackDayTotSetAmt AS (
			SELECT
				iou.wAgentCodeIn, 
                SUM(CASE WHEN RIGHT(wTranType, 1) = 'O' THEN 1 ELSE -1 END * 
					case when (@pCurrCode = '' or @pCurrCode = 'HKD') then iou.wAmountHKD else iou.wAmount end ) AS wAmount,
	            SUM(CASE WHEN RIGHT(wTranType, 1) = 'O' AND DATEDIFF(DAY, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime), @pDateTime) > ISNULL(iou.wCreditDay, 0) THEN 1 ELSE 0 END) AS wIsOverDue,
                wCurDateTime = MAX(ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime)) 
		    FROM
    			eIOUTran iou WITH (NOLOCK)
	        INNER JOIN
    	    	#sIncludeAgentCodeIn fil ON iou.wAgentCodeIn = fil.wAgentCodeIn
        	INNER JOIN
	        	cteBackDayOutstanding bdo ON bdo.wAgentCodeIn = iou.wAgentCodeIn AND bdo.wRefNo = iou.wRefNo
		    WHERE
	         	wCurDateTime <= @pDateTime
	        AND
    	    	(@pCompNo=0 OR iou.wCompNo = @pCompNo)
			AND 
				(@pCageCodeIn = '' OR iou.wCageCodeIn = @pCageCodeIn)
			AND 
				(@pCurrCode = '' OR iou.wCurrCode = @pCurrCode)
            GROUP BY
            	iou.wAgentCodeIn
            HAVING
            	SUM(CASE WHEN RIGHT(wTranType, 1) = 'O' THEN 1 ELSE -1 END * (wAmount * wFxRate)) > 0
       ), cteBackDayPenalty AS (
			SELECT 
            	iouP.wAgentCodeIn, SUM(ROUND((iouPD.wCurPenalty * iouPD.wFxRate),4)) AS wPenaltyAmt 
            FROM 
            	eIOUPenalty iouP WITH (NOLOCK)
            INNER JOIN
            	eIOUPenaltyDtl iouPD WITH (NOLOCK) ON iouPD.wStatus='A' AND iouP.RowID = iouPD.wPenaltyRID
	        INNER JOIN
    	    	#sIncludeAgentCodeIn fil ON iouP.wAgentCodeIn = fil.wAgentCodeIn
            WHERE
            	iouP.wActionType = ''
			AND 
				iouP.wMType = 'IOU'
            AND
            	iouP.wDisable_Current = 0
            AND
            	iouP.wDisable_Permanent = 0
            AND
            	iouPD.wDate <= @pDateTime
			AND
				(@pCurrCode = '' OR iouPD.wCurrCode = @pCurrCode)
--            AND
--            	(iouP.wStatus = 'O' OR (iouP.wStatus = 'C' AND ISNULL(iouP.wLastSettleDate,GETDATE()) >= @pDateTime))
            GROUP BY 
            	iouP.wAgentCodeIn
		), cteBackDayPenaltyReturn AS (
        	SELECT 
            	iouP.wAgentCodeIn, SUM(ROUND((iouP.wOutAmt * iouP.wFxRate),4)) AS wPenaltySettleAmt
            FROM 
            	eIOUPenalty iouP WITH (NOLOCK)
	        INNER JOIN
    	    	#sIncludeAgentCodeIn fil ON iouP.wAgentCodeIn = fil.wAgentCodeIn
	    	WHERE 
            	iouP.wActionType = 'ADJ'
			AND 
				iouP.wMType = 'IOU'
            AND 
            	iouP.wCurDateTime <= @pDateTime  
			AND
				(@pCurrCode = '' OR iouP.wCurrCode = @pCurrCode)
            GROUP BY 
            	iouP.wAgentCodeIn
        )

		--SELECT * FROM cteBackDayTotSetAmt
        --RETURN;
      
		SELECT
	    	a.wCName AS wAgentCName, a.wAgentCode, a.wAgentCodeIn,
			ISNULL(bdout.wAmount,0) AS wAmount,
            CAST(ISNULL(ISNULL(iouP.wPenaltyAmt,0) - ISNULL(iouPD.wPenaltySettleAmt,0),0) AS NUMERIC(18,4)) AS wPenaltyAmt,
            ISNULL(bdout.wIsOverDue,0) AS wIsOverDue, bdout.wCurDatetime
		FROM
	        mAgent a WITH (NOLOCK)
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
/*        	ISNULL(bdout.wAmount, 0) != 0
        OR
        	ISNULL(iouP.wPenaltyAmt, 0) != 0 */
		ORDER BY
			ISNULL(bdout.wCurDatetime, GETDATE()) DESC, a.wSort1 ,a.wSort2, a.wSort3	
            
    END

	IF OBJECT_ID('tempdb..#sIncludeAgentCodeIn') IS NOT NULL
		DROP TABLE #sIncludeAgentCodeIn

END




GO
GRANT EXECUTE ON  [apiGet].[UO_GetIOUSummary] TO [ITUserSU]
GO

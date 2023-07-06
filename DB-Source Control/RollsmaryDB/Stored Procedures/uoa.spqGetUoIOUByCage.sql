SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [uoa].[spqGetUoIOUByCage]
(   -- account_A2
    -- exec [uoa].[spqGetUoIOUByCage] '1000010180', '10', 'A', '2013-04-09'
	@pAgentCodeIn varchar(14),
	@pCompNo AS 		INT,
	@pMode AS	 		VARCHAR(1), --A for All 個人及下線,P for Person 個人,S for Subordinate 下線
   	@pDateTime AS		DATETIME2 = '0001-01-01 00:00:00'
)
AS
BEGIN
	SET NOCOUNT ON;
	
    SET @pDateTime = ISNULL(@pDateTime,'0001-01-01 00:00:00')
	DECLARE @sAgentCode nvarchar(20) ,
			@sType VARCHAR(10)
	SELECT @sAgentCode =  ma.wAgentCode,@sType = ma.wType FROM dbo.mAgent ma WHERE ma.wAgentCodeIn = @pAgentCodeIn
	 IF (@sType != 'AGENT') BEGIN
		SELECT @pAgentCodeIn = wAgentCodeIn FROM dbo.mAgent ma WHERE ma.wAgentCode = @sAgentCode AND ma.wType = 'AGENT' AND ma.wStatus = 'A'
	 END

    
	DECLARE
    	@sYearMth varchar(6)
        
    IF (@pDateTime = '0001-01-01 00:00:00')
        SELECT TOP 1 @sYearMth = (wYear + wMonth) FROM mSettlePeriod WHERE wCompNo=@pCompNo AND @pDateTime BETWEEN wStartDateTime AND wEndDateTime
    ELSE 
	    SELECT TOP 1 @sYearMth = (wYear + wMonth) FROM mSettlePeriod WHERE wCompNo=@pCompNo AND GETDATE() BETWEEN wStartDateTime AND wEndDateTime
    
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
	IF @pDateTime IS NULL OR @pDateTime = '0001-01-01 00:00:00' BEGIN
		SELECT
	    	iou.wCompNo, c.wCName AS wCompCName, a.wCName AS wAgentCName, a.wAgentCode, iou.wAgentCodeIn,
			SUM(ISNULL(iou.wAmountHKD,0) - ISNULL(iou.wTotSetAmtHKD,0)) AS wAmount
		FROM
			eIOUTran iou WITH (NOLOCK)
        INNER JOIN
        	#sIncludeAgentCodeIn fil ON iou.wAgentCodeIn = fil.wAgentCodeIn
		INNER JOIN
			mAgent a WITH (NOLOCK) ON a.wAgentCodeIn = iou.wAgentCodeIn
		INNER JOIN 
			mCompany c WITH (NOLOCK) ON iou.wCompNo = c.wCompNo
		WHERE
    	 	(@pCompNo = 0 OR iou.wCompNo = @pCompNo)
		AND
         	iou.wStatus = 'O'
		AND
         	iou.wTranType IN ('SO','IO','CIO','PO')
		GROUP BY
			iou.wCompNo, c.wCName, a.wCName, a.wAgentCode, iou.wAgentCodeIn, a.wSort1 ,a.wSort2, a.wSort3
		ORDER BY
			a.wSort1 ,a.wSort2, a.wSort3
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
            	(@pCompNo=0 OR iou.wCompNo=@pCompNo)
            AND
            	wCurDateTime <= @pDateTime
			AND
    	     	iou.wTranType IN ('SO','IO','CIO','PO')
            AND
            	(
            		iou.wStatus = 'O'
                OR 
                	(iou.wStatus='C' AND iou.wLastSettleDate >= @pDateTime)
                )
            GROUP BY 
            	iou.wAgentCodeIn, iou.wRefNo
        ), cteBackDayTotSetAmt AS (
			SELECT
				iou.wCompNo, iou.wAgentCodeIn, SUM(CASE WHEN wTranType IN ('SO','IO','CIO','PO') THEN 1 ELSE -1 END * wAmountHKD) AS wAmount
		    FROM
    			eIOUTran iou WITH (NOLOCK)
	        INNER JOIN
    	    	#sIncludeAgentCodeIn fil ON iou.wAgentCodeIn = fil.wAgentCodeIn
        	LEFT JOIN
	        	cteBackDayOutstanding bdo ON bdo.wAgentCodeIn = iou.wAgentCodeIn AND bdo.wRefNo = iou.wRefNo
		    WHERE
    			(@pCompNo = 0 OR wCompNo = @pCompNo)
        	AND
	         	wCurDateTime <= @pDateTime
            GROUP BY
            	iou.wCompNo, iou.wAgentCodeIn
            HAVING
            	SUM(CASE WHEN wTranType IN ('SO','IO','CIO','PO') THEN 1 ELSE -1 END * wAmountHKD) > 0
        )

		

--		SELECT * FROM #sIncludeAgentCodeIn where wAgentCodeIn='1000031210'
--        RETURN
      
		SELECT
	    	c.wCompNo, c.wCName AS wCompCName, a.wCName AS wAgentCName, a.wAgentCode, a.wAgentCodeIn,
			SUM(bdout.wAmount) AS wAmount
		FROM
	        mAgent a WITH (NOLOCK)
		INNER JOIN
   	    	#sIncludeAgentCodeIn fil ON a.wAgentCodeIn = fil.wAgentCodeIn
		INNER JOIN
         	cteBackDayTotSetAmt bdout ON bdout.wAgentCodeIn = a.wAgentCodeIn
        INNER JOIN
        	mCompany c WITH (NOLOCK) ON c.wCompNo = bdout.wCompNo
		GROUP BY
			c.wCompNo, c.wCName, a.wCName, a.wAgentCode, a.wAgentCodeIn, a.wSort1 ,a.wSort2, a.wSort3
		ORDER BY
			a.wSort1 ,a.wSort2, a.wSort3

    END

	IF OBJECT_ID('tempdb..#sIncludeAgentCodeIn') IS NOT NULL
		DROP TABLE #sIncludeAgentCodeIn

END




GO

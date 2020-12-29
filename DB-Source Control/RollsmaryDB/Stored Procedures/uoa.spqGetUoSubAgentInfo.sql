SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [uoa].[spqGetUoSubAgentInfo]
(	
	--account_C1.1
	/*
		exec uoa.spqGetUoSubAgentInfo '1000010180', '', ''
		exec uoa.spqGetUoSubAgentInfo '1000010180', '001組 1608', ''
		exec uoa.spqGetUoSubAgentInfo '1000010180', '陳', ''
	*/
	@pAgentCodeIn varchar(14),
	@pSearchKey AS 		nvarchar(100),
    @pOrderKey AS		VARCHAR(10) = 'CRTDT' -- CRTDT / ROLLING / IOU
)
AS
BEGIN
	SET NOCOUNT ON;
    
    
    -- FOR EDMX
    /*
    SELECT
    	wAgentCode = CAST('' AS VARCHAR(20)), 
        wAgentCodeIn = CAST('' AS VARCHAR(20)), 
        wTel = CAST('' AS VARCHAR(20)), 
        wAgentCName = CAST('' AS VARCHAR(20)),
        wCreditAmt = CAST(0 AS NUMERIC(18, 4)),
        wCreateDate = GETDATE(),
        wRollingAmt = CAST(0 AS NUMERIC(18, 4)),
        wIOUAmt = CAST(0 AS NUMERIC(18, 4))
	RETURN;
    */
	DECLARE @sAgentCode nvarchar(20) ,
			@sType VARCHAR(10)
	 SELECT @sAgentCode =  ma.wAgentCode,@sType = ma.wType FROM dbo.mAgent ma WHERE ma.wAgentCodeIn = @pAgentCodeIn
	 IF (@sType != 'AGENT') BEGIN
		SELECT @pAgentCodeIn = wAgentCodeIn FROM dbo.mAgent ma WHERE ma.wAgentCode = @sAgentCode AND ma.wType = 'AGENT' AND ma.wStatus = 'A'
	 END

	DECLARE 
    	@sYearMth varchar(6),
        @sYear varchar(4),
        @sMonth varchar(2)
	SELECT @sYear = MAX(wYear), @sMonth = MAX(wMonth) FROM mSettlePeriod sp WHERE GETDATE() BETWEEN sp.wStartDateTime AND sp.wEndDateTime
	SET @sYearMth = @sYear + @sMonth;
    
	SET @pSearchKey = replace(@pSearchKey, ' ', '')
    -- Result
	SELECT
    	DISTINCT
    	a.wAgentCode, a.wAgentCodeIn, dbo.fnGetReformatTel(a.wTel) AS wTel, a.wCName AS wAgentCName,
        a.wCreateDate,
        wCreditAmt = CAST(ct.wCreditAmt + ct.wCreditCapitalAmt AS NUMERIC(18, 4))
    INTO
    	#sResult
    FROM
    	mAgent a
    INNER JOIN
    	dbo.fnGetLevelListWithFilter(NULL, @sYearMth, 'N', 'N', '', @pAgentCodeIn, 0, 'N') al ON a.wAgentCodeIn = al.wAgentCodeIn
    LEFT JOIN
    	eCreditTran ct ON a.wAgentCodeIn = ct.wAgentCodeIn AND ct.wStatus = 'O' AND (ct.wCreditAmt + ct.wCreditCapitalAmt) > 0
    WHERE
    	al.wAgentCodeIn != @pAgentCodeIn
    AND
    	al.wLevel > 0
	AND
		a.wStatus = 'A' 
	AND
		(@pSearchKey = '' Or replace(a.wAgentCode,' ','') = @pSearchKey Or replace(a.wAgentCode_Old,' ','') = @pSearchKey Or replace(a.wAgentCode_Src,' ','') = @pSearchKey Or
		 replace(a.wCName,' ','') like '%'+@pSearchKey+'%')
    AND
    	ISNULL(a.wSort3,'') = '';
	--SELECT @sYearMth, @pAgentCodeIn
    --SELECT * FROM #sResult
    --RETURN;
    
	IF @pOrderKey = 'ROLLING' BEGIN
    	;WITH cteSorting AS (
	        SELECT 
            	rtd.wAgentCodeIn, SUM(rtd.wRolling * rtd.wFxRate) AS wRolling 
            FROM 
            	eRollTranDtl rtd 
			INNER JOIN
				eRollTran rt ON rt.wTranNo = rtd.wTranNo
            WHERE 
            	wYear = @sYear AND wMonth = @sMonth
				AND ISNULL(rt.wShowType,'') in ('','BX','E')
            GROUP BY
            	rtd.wAgentCodeIn
        )
        
    	SELECT 
        	r.*,
            wRollingAmt = CAST(ISNULL(rtd.wRolling, 0) AS NUMERIC(18, 4)),
            wIOUAmt = CAST(0 AS NUMERIC(18, 4))
        FROM 
        	#sResult r
        LEFT JOIN
        	cteSorting rtd ON rtd.wAgentCodeIn = r.wAgentCodeIn-- AND wYear = @sYear AND wMonth = @sMonth
        ORDER BY
        	ISNULL(rtd.wRolling, 0) DESC 
        	
    END
    ELSE IF @pOrderkey = 'IOU' BEGIN
    	;WITH cteSorting AS (
	        SELECT 
            	wAgentCodeIn, SUM(wAmountHKD - ISNULL(wTotSetAmtHKD, 0)) AS wAmount 
            FROM 
            	eIOUTran iou 
            WHERE 
            	RIGHT(wTranType, 1) = 'O' AND wStatus = 'O'
            GROUP BY
            	wAgentCodeIn
        )
        
    	SELECT 
        	r.*,
            wRollingAmt = CAST(0 AS NUMERIC(18, 4)),
            wIOUAmt = CAST(ISNULL(iou.wAmount, 0) AS NUMERIC(18,4))
        FROM 
        	#sResult r
        LEFT JOIN
        	cteSorting iou ON iou.wAgentCodeIn = r.wAgentCodeIn
        ORDER BY
        	ISNULL(iou.wAmount, 0) DESC 
    END
    ELSE BEGIN
    	SELECT
        	r.*,
            wRollingAmt = CAST(0 AS NUMERIC(18, 4)),
            wIOUAmt = CAST(0 AS NUMERIC(18, 4))
        FROM 
        	#sResult r
        LEFT JOIN
        	mAgent a ON a.wAgentCodeIn = r.wAgentCodeIn
        ORDER BY
        	a.wCreateDate DESC 
    END	
END



GO

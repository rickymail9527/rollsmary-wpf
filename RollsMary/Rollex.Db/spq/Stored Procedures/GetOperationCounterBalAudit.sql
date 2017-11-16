CREATE PROCEDURE [spq].[GetOperationCounterBalAudit]
(
	/*
		版面：轉碼-->營運櫃數表-->大薄+貸款 = 現金+外館碼+現金碼+泥碼+本票+掛數
	*/
	-- exec dbo.spqGetOperationCounterBalAudit 10, '1000000001', '2013-02-12', '2', '',''
	-- exec dbo.spqGetOperationCounterBalAudit 21, '2100000001', '2013-02-04', '2', '','','HKD',1
	-- exec spq.GetOperationCounterBalAudit 21, '2100000001', '2013-02-04', '2', ''
	@pCompNo	INT,
	@pCageCodeIn varchar(14),
	@pDate		DATETIME2(6),
	@pShift		VARCHAR(1),
	@pLineGrp nvarchar(10)
)
AS
BEGIN
	SET NOCOUNT ON;
	SET FMTONLY OFF;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
    
    IF (@pLineGrp IS NULL) RETURN;
    -- Only Shift 3 use this at the moment
    --SET @pShift = 3; 
    
    DECLARE 
    	@sAuditRowID					BIGINT = 0,
		@sCounterExcludeLineGrp			NVARCHAR(MAX),
		@sPeriodCodeIn 					varchar(14),
		@sYearMth 						varchar(6),
        @sTotalChipOAmt					NUMERIC(18,4),
        @sTotalIOUAmt					NUMERIC(18,4),
        @sShiftCHipOInAmt				NUMERIC(18,4),
        @sShiftCHipOOutAmt				NUMERIC(18,4),
        @sShiftIOUInAmt					NUMERIC(18,4),
        @sShiftIOUOutAmt				NUMERIC(18,4),
        @sShiftRollingAmt				NUMERIC(18,4),
        @sFxRate						NUMERIC(12,6),
		@sCurrCode 						varchar(3) ='HKD' ,
		@sExcludeAgentCodeIn			VARCHAR(MAX)

	/*DECLARE @sRtn TABLE(
		wTotalChipOAmt		numeric(18,4),
		wTotalIOUAmt		numeric(18,4),
		wShiftChipOInAmt	numeric(18,4),
		wShiftChipOOutAmt	numeric(18,4),
		wShiftIOUInAmt		numeric(18,4),
		wShiftIOUOutAmt		numeric(18,4),
		wShiftRollingAmt	numeric(18,4),
		RowID				bigint,   
		wBalToBeSettledAmt	numeric(18,4),
		wCageCodeIn			varchar(14),	     	     
		wCashAmt			numeric(18,4),  
		wCashChipAmt		numeric(18,4),  
		wCompNo				int,  
		wCurrCode			varchar(3),     	     
		wDate				date, 
		wFxRate				numeric(12,6),
		wLineGrp			nvarchar(10),	     	     
		wNNChipAmt			numeric	(18,4),    
		wNNChipForeignAmt	numeric	(18,4),    
		wPromissoryNoteAmt	numeric	(18,4),    
		wShift				char	(1),     	     
		wType				char	(1),	     	     
		wUpdBy				bigint,
		wUpdDt				datetime2(7),
		wExcludeAgentCodeIn VARCHAR(MAX)
	)
	SELECT * FROM @sRtn sr RETURN */

/*
--For Silverlight edmx Model
    SELECT
        wTotalChipOAmt	=	CAST(ISNULL(@sTotalChipOAmt, 0) 
         AS NUMERIC(18,4)),
        wTotalIOUAmt	=	ISNULL(@sTotalIOUAmt, 0) ,
        @sShiftCHipOInAmt	AS wShiftChipOInAmt,
        @sShiftCHipOOutAmt	AS wShiftChipOOutAmt,
        @sShiftIOUInAmt		AS wShiftIOUInAmt,
        @sShiftIOUOutAmt	AS wShiftIOUOutAmt,
        @sShiftRollingAmt	AS wShiftRollingAmt,
        *
	FROM 
    	eCounterBalAudit 
 --   WHERE 
 --   	wCompNo = @pCompNo 
 --   AND 
 --   	wCageCodeIn = @pCageCodeIn 
 --   AND 
 --   	wDate = @pDate 
 --   AND 
 --   	wShift = ISNULL(@pShift,3) 
 --   AND 
 --   	wLineGrp = @pLineGrp
	--ORDER BY
	--	wCompNo
 --   	wLineGrp = @pLineGrp
--End
	RETURN     
*/        
	SELECT @sCurrCode = wCurrCode FROM mCompany WHERE wCompNo  = @pCompNo

	
    SELECT @sAuditRowID = MAX(RowID) FROM eCounterBalAudit WHERE wCompNo = @pCompNo AND wCageCodeIn = @pCageCodeIn AND wDate = @pDate AND wShift = ISNULL(@pShift,3) AND wLineGrp = @pLineGrp AND wType = 'B'
    
    -- Create a new record
    IF (ISNULL(@sAuditRowID,0) = 0) BEGIN
    	INSERT INTO
        	eCounterBalAudit(wCompNo, wCageCodeIn, wDate, wShift,wType ,wLineGrp,wCurrCode,wFxRate)
        VALUES
        	(@pCompNo, @pCageCodeIn, @pDate, ISNULL(@pShift,3),'B', @pLineGrp,@sCurrCode,@sFxRate)
            
        SET @sAuditRowID = @@IDENTITY
    END
    
    --Excluded LineGrp
	SELECT 
    	@sPeriodCodeIn = wPeriodCodeIn, 
        @sYearMth = wYear + wMonth 
    FROM 
    	mSettlePeriod 
	WHERE 
    	wCompNo = @pCompNo and wCageCodeIn = @pCageCodeIn
    AND 
    	@pDate BETWEEN wStartDate AND wEndDate
        
	SET @sCounterExcludeLineGrp = ISNULL((SELECT wCounterExcludeLineGrp FROM mCompanyLineGrp WHERE wLineGrp = @pLineGrp AND wCompNo = @pCompNo AND wCageCodeIn = @pCageCodeIn AND (wEffectYearMth <= @sYearMth AND (wExpireYearMth='' OR wExpireYearMth>= @sYearMth))),'') --2017-04-28 加上 wCageCodeIn的判斷
    
	SET @sFxRate = isnull((Select top 1 wFxRate FROM dbo.fnGetCurrList(@sCurrCode, 'HKD', @sYearMth, '', '')), 0)


    --Excluded Agent
    --temp table method
    
	CREATE TABLE #sExcludeAgentCodeIn (
		wAgentCodeIn varchar(14)
        --primary key (wAgentCodeIn)
	)

	IF (@pLineGrp = '') BEGIN
		IF (ISNULL(@sCounterExcludeLineGrp, '') != '') BEGIN
			INSERT INTO 
    			#sExcludeAgentCodeIn
			SELECT wAgentCodeIn 
			FROM mAgent ag
			INNER JOIN (SELECT item AS wLineGrp FROM dbo.fnSplit(@sCounterExcludeLineGrp,',')) AS ex ON ex.wLineGrp In (ag.wLineGrp, ag.wViewGrp) --2017-4-26  R#30371 加上wLineGrp處理，參考舊版sp:spqGetOperationCounterBalAudit
		END
    END
    ELSE BEGIN
			INSERT INTO 
    			#sExcludeAgentCodeIn
			SELECT wAgentCodeIn 
			FROM mAgent 
			WHERE ISNULL(wLineGrp,'') != @pLineGrp AND ISNULL(wViewGrp,'') != @pLineGrp --2017-4-26  R#30371 加上wLineGrp處理，參考舊版sp:spqGetOperationCounterBalAudit
    END    	
    
	SELECT @sExcludeAgentCodeIn = STUFF(
			(SELECT ',' + wAgentCodeIn
			FROM
				#sExcludeAgentCodeIn
			FOR XML PATH('')),1,1,'');

    --PRINT @pLIneGrp
	--SELECT * FROM #sExcludeAgentCodeIn ORDER BY wAgentCodeIn
	--RETURN
	-- Daily Operation for now
	--SET @pShift = NULL
    
    -- 總大薄, 總存款
	SELECT
		@sTotalChipOAmt = SUM(ROUND(wAmount, 2) * (CASE WHEN wTranType = 'CS' THEN 1 ELSE -1 END)),
        @sShiftCHipOInAmt = SUM(CASE WHEN wTranType='CS' AND wDate=@pDate AND (@pShift IS NULL OR wShift=@pShift) THEN (wAmount) ELSE 0 END),
        @sShiftCHipOOutAmt = SUM(CASE WHEN wTranType='CR' AND wDate=@pDate AND (@pShift IS NULL OR wShift=@pShift) THEN (wAmount) ELSE 0 END)
	FROM
    	eCapitalTran ct 
	WHERE
    	ct.wAgentCodeIn NOT IN (SELECT wAgentCOdeIn FROM #sExcludeAgentCodeIn)
    AND
		wCompNo = @pCompNo
	AND
		wCageCodeIn = @pCageCodeIn
	AND
		(wDate<@pDate OR (wDate = @pDate AND (@pShift IS NULL OR wShift<=@pShift)))
	AND
		wType = 'O'
    

    -- 總貸款
	SELECT
		@sTotalIOUAmt = SUM(wAmountHKD * (CASE WHEN wTranType IN ('SO','IO','CIO') THEN 1 ELSE -1 END)),
        @sShiftIOUInAmt = SUM(CASE WHEN wDate = @pDate AND (@pShift IS NULL OR wShift=@pShift) AND wTranType IN ('SO','IO','CIO') THEN wAmountHKD ELSE 0 END),
        @sShiftIOUOutAmt = SUM(CASE WHEN wDate = @pDate AND (@pShift IS NULL OR wShift=@pShift) AND wTranType IN ('SR','IR','CIR') THEN wAmountHKD ELSE 0 END)
	FROM 
		eSpecialIOUTran iou WITH (NOLOCK)
	WHERE
    	iou.wAgentCodeIn NOT IN (SELECT wAgentCOdeIn FROM #sExcludeAgentCodeIn)
    AND
		wCompNo = @pCompNo
	AND
		wCageCodeIn = @pCageCodeIn
	AND
		(wDate<@pDate OR (wDate = @pDate AND (@pShift IS NULL OR wShift<=@pShift)))
	AND
		wType = 'Y'

	DECLARE @sOpNewDbFlow  VARCHAR(1);
	SET @sOpNewDbFlow =  [dbo].[fnGetIsOpNewDbFlow]();
	IF ISNULL(@sOpNewDbFlow,'') <> 'Y'
	BEGIN
		-- 轉碼
		SELECT
    		@sShiftRollingAmt = SUM(rtd.wRolling)
		FROM
    		eOperateTranDtl rtd
		INNER JOIN
    		eOperateTran rt ON rtd.wOperateTranRID = rt.RowID
		WHERE
    		rt.wAgentCodeIn NOT IN (SELECT wAgentCOdeIn FROM #sExcludeAgentCodeIn)
		AND
    		rtd.wCompNo = @pCompNo
		AND
			(rtd.wDate = @pDate AND (@pShift IS NULL OR rtd.wShift<=@pShift))
	END
        
    SELECT
         wTotalChipOAmt	=	CAST(ISNULL(@sTotalChipOAmt, 0) AS NUMERIC(18,4)),wTotalIOUAmt	=	ISNULL(@sTotalIOUAmt, 0) ,
        @sShiftCHipOInAmt	AS wShiftChipOInAmt,@sShiftCHipOOutAmt	AS wShiftChipOOutAmt, @sShiftIOUInAmt AS wShiftIOUInAmt,
        @sShiftIOUOutAmt	AS wShiftIOUOutAmt,@sShiftRollingAmt	AS wShiftRollingAmt,e.RowID,e.wBalToBeSettledAmt,
		e.wCageCodeIn,e.wCashAmt,e.wCashChipAmt,e.wCompNo, e.wCageCodeIn, e.wCurrCode,e.wDate,e.wFxRate,e.wLineGrp,e.wNNChipAmt,
		e.wNNChipForeignAmt,e.wPromissoryNoteAmt,e.wShift,e.wType,e.wUpdBy,e.wUpdDt,@sExcludeAgentCodeIn AS wExcludeAgentCodeIn
	FROM 
    	eCounterBalAudit as e
    WHERE 
    	wCompNo = @pCompNo 
    AND 
    	wCageCodeIn = @pCageCodeIn 
    AND 
    	wDate = @pDate 
    AND 
    	wShift = ISNULL(@pShift,3) 
    AND 
    	wLineGrp = @pLineGrp
	AND 
		wType = 'B'
	ORDER BY
		wCompNo, e.wCageCodeIn
    PRINT @pShift

	IF OBJECT_ID('tempdb..#sExcludeAgentCodeIn') IS NOT NULL
		DROP TABLE #sExcludeAgentCodeIn
END
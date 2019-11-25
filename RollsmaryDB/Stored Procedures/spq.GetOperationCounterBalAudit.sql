SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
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
	SELECT @sCurrCode = wCurrCode FROM dbo.mCompany WHERE wCompNo  = @pCompNo

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(@pDate)
	DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchTeamMembers VARCHAR(1),
				@sUseArchCounterBalAudit VARCHAR(1);

		SET @sTable = 'eCounterBalAudit';
		SET @sDateTime = @pDate;
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                    @pDateTime = @sDateTime,	 -- varchar(20)
							@pUseArch = @sUseArchCounterBalAudit OUTPUT;	--varchar(1)

	;WITH cteAllCounterBalAudit AS (
		SELECT ecba.RowID, ecba.wCompNo, ecba.wCageCodeIn, ecba.wDate, ecba.wShift, ecba.wLineGrp, ecba.wType, ecba.wCurrCode FROM dbo.eCounterBalAudit AS ecba WITH (nolock)
		UNION ALL
		SELECT vcba.RowID, vcba.wCompNo, vcba.wCageCodeIn, vcba.wDate, vcba.wShift, vcba.wLineGrp, vcba.wType, vcba.wCurrCode  FROM arch.vwCounterBalAudit AS vcba WITH (nolock) WHERE @sUseArchCounterBalAudit = 'Y'
	)
    SELECT @sAuditRowID = MAX(cteAllCounterBalAudit.RowID)
	FROM cteAllCounterBalAudit
	WHERE cteAllCounterBalAudit.wCompNo = @pCompNo
		AND cteAllCounterBalAudit.wCageCodeIn = @pCageCodeIn
		AND cteAllCounterBalAudit.wDate = @pDate
		AND cteAllCounterBalAudit.wShift = ISNULL(@pShift, 3)
		AND cteAllCounterBalAudit.wLineGrp = @pLineGrp
		AND cteAllCounterBalAudit.wType = 'B'
    
    -- Create a new record
    IF (ISNULL(@sAuditRowID,0) = 0) BEGIN
    	INSERT INTO
        	dbo.eCounterBalAudit(wCompNo, wCageCodeIn, wDate, wShift,wType ,wLineGrp,wCurrCode,wFxRate)
        VALUES
        	(@pCompNo, @pCageCodeIn, @pDate, ISNULL(@pShift,3),'B', @pLineGrp,@sCurrCode,@sFxRate)
            
        SET @sAuditRowID = @@IDENTITY
    END
    
    --Excluded LineGrp
	SELECT 
    	@sPeriodCodeIn = wPeriodCodeIn, 
        @sYearMth = wYear + wMonth 
    FROM 
    	dbo.mSettlePeriod 
	WHERE 
    	wCompNo = @pCompNo and wCageCodeIn = @pCageCodeIn
    AND 
    	@pDate BETWEEN wStartDate AND wEndDate
        
	SET @sCounterExcludeLineGrp = ISNULL((SELECT wCounterExcludeLineGrp FROM dbo.mCompanyLineGrp WHERE wLineGrp = @pLineGrp AND wCompNo = @pCompNo AND wCageCodeIn = @pCageCodeIn AND (wEffectYearMth <= @sYearMth AND (wExpireYearMth='' OR wExpireYearMth>= @sYearMth))),'') --2017-04-28 加上 wCageCodeIn的判斷
    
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
			SELECT ag.wAgentCodeIn 
			FROM dbo.mAgent ag
			INNER JOIN (SELECT item AS wLineGrp FROM dbo.fnSplit(@sCounterExcludeLineGrp,',')) AS ex ON ex.wLineGrp In (ag.wLineGrp, ag.wViewGrp) --2017-4-26  R#30371 加上wLineGrp處理，參考舊版sp:spqGetOperationCounterBalAudit
		END
    END
    ELSE BEGIN
			INSERT INTO 
    			#sExcludeAgentCodeIn
			SELECT wAgentCodeIn 
			FROM dbo.mAgent 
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
	;WITH cteAllCapitalTran AS (
		SELECT ect.RowID, ect.wAgentCodeIn, ect.wCompNo, ect.wCageCodeIn, ect.wDate, ect.wShift, ect.wType, ect.wTranType, ect.wAmount 
		FROM dbo.eCapitalTran AS ect WITH (nolock)
		UNION ALL
		SELECT vct.RowID, vct.wAgentCodeIn, vct.wCompNo, vct.wCageCodeIn, vct.wDate, vct.wShift, vct.wType, vct.wTranType, vct.wAmount  
		FROM arch.vwCapitalTran AS vct WITH (nolock)
	)
	SELECT
		@sTotalChipOAmt = SUM(ROUND(ct.wAmount, 2) * (CASE WHEN ct.wTranType = 'CS' THEN 1 ELSE -1 END)),
        @sShiftCHipOInAmt = SUM(CASE WHEN ct.wTranType='CS' AND ct.wDate=@pDate AND (@pShift IS NULL OR ct.wShift=@pShift) THEN (ct.wAmount) ELSE 0 END),
        @sShiftCHipOOutAmt = SUM(CASE WHEN ct.wTranType='CR' AND ct.wDate=@pDate AND (@pShift IS NULL OR ct.wShift=@pShift) THEN (ct.wAmount) ELSE 0 END)
	FROM
    	cteAllCapitalTran ct 
	WHERE
    	ct.wAgentCodeIn NOT IN (SELECT wAgentCOdeIn FROM #sExcludeAgentCodeIn)
    AND
		ct.wCompNo = @pCompNo
	AND
		ct.wCageCodeIn = @pCageCodeIn
	AND
		(ct.wDate<@pDate OR (ct.wDate = @pDate AND (@pShift IS NULL OR ct.wShift<=@pShift)))
	AND
		ct.wType = 'O'
    

    -- 總貸款
	;WITH cteAllSpecialIOUTran AS (
		SELECT RowID, wAgentCodeIn, wCompNo, wCageCodeIn, wDate, wShift, wType, wAmountHKD, wTranType FROM dbo.eSpecialIOUTran AS esit
		UNION ALL
		SELECT RowID, wAgentCodeIn, wCompNo, wCageCodeIn, wDate, wShift, wType, wAmountHKD, wTranType FROM arch.vwSpecialIOUTran AS vsit
	)
	SELECT
		@sTotalIOUAmt = SUM(iou.wAmountHKD * (CASE WHEN iou.wTranType IN ('SO','IO','CIO') THEN 1 ELSE -1 END)),
        @sShiftIOUInAmt = SUM(CASE WHEN iou.wDate = @pDate AND (@pShift IS NULL OR iou.wShift=@pShift) AND iou.wTranType IN ('SO','IO','CIO') THEN iou.wAmountHKD ELSE 0 END),
        @sShiftIOUOutAmt = SUM(CASE WHEN iou.wDate = @pDate AND (@pShift IS NULL OR iou.wShift=@pShift) AND iou.wTranType IN ('SR','IR','CIR') THEN iou.wAmountHKD ELSE 0 END)
	FROM 
		cteAllSpecialIOUTran iou WITH (NOLOCK)
	WHERE
    	iou.wAgentCodeIn NOT IN (SELECT wAgentCOdeIn FROM #sExcludeAgentCodeIn)
    AND
		iou.wCompNo = @pCompNo
	AND
		iou.wCageCodeIn = @pCageCodeIn
	AND
		(iou.wDate<@pDate OR (iou.wDate = @pDate AND (@pShift IS NULL OR iou.wShift<=@pShift)))
	AND
		iou.wType = 'Y'

	DECLARE @sOpNewDbFlow  VARCHAR(1);
	SET @sOpNewDbFlow =  dbo.fnGetIsOpNewDbFlow();
	IF ISNULL(@sOpNewDbFlow,'') <> 'Y'
	BEGIN
		-- 轉碼
		WITH cteAllOperateTran AS (
		  SELECT eot.RowID, eot.wAgentCodeIn FROM dbo.eOperateTran AS eot
		--   UNION ALL
		--   SELECT vot.RowID, vot.wAgentCodeIn FROM arch.vwOperateTran AS vot
		),
		cteAllOperateTranDtl AS (
		  SELECT wRolling, wOperateTranRID, wCompNo, wDate, wShift FROM dbo.eOperateTranDtl AS eotd
		--   UNION ALL
		--   SELECT wRolling, wOperateTranRID, wCompNo, wDate, wShift FROM arch.vwOperateTranDtl AS votd
		)
		SELECT
    		@sShiftRollingAmt = SUM(rtd.wRolling)
		FROM
    		cteAllOperateTranDtl rtd
		INNER JOIN
    		cteAllOperateTran rt ON rtd.wOperateTranRID = rt.RowID
		WHERE
    		rt.wAgentCodeIn NOT IN (SELECT wAgentCOdeIn FROM #sExcludeAgentCodeIn)
		AND
    		rtd.wCompNo = @pCompNo
		AND
			(rtd.wDate = @pDate AND (@pShift IS NULL OR rtd.wShift<=@pShift))
	END
       
	;WITH cteAllCounterBalAudit AS (
		SELECT ecba.RowID, ecba.wCompNo, ecba.wCageCodeIn, ecba.wDate, ecba.wShift, ecba.wLineGrp, ecba.wType, ecba.wCurrCode, ecba.wBalToBeSettledAmt, ecba.wCashAmt, ecba.wCashChipAmt,
		ecba.wFxRate, ecba.wNNChipAmt, ecba.wNNChipForeignAmt, ecba.wPromissoryNoteAmt, ecba.wUpdBy, ecba.wUpdDt
		FROM dbo.eCounterBalAudit AS ecba WITH (nolock)
		UNION ALL
		SELECT vcba.RowID, vcba.wCompNo, vcba.wCageCodeIn, vcba.wDate, vcba.wShift, vcba.wLineGrp, vcba.wType, vcba.wCurrCode, vcba.wBalToBeSettledAmt, vcba.wCashAmt, vcba.wCashChipAmt,
		vcba.wFxRate, vcba.wNNChipAmt, vcba.wNNChipForeignAmt, vcba.wPromissoryNoteAmt, vcba.wUpdBy, vcba.wUpdDt
		FROM arch.vwCounterBalAudit AS vcba WITH (nolock) WHERE @sUseArchCounterBalAudit = 'Y'
	)
    SELECT
         wTotalChipOAmt	=	CAST(ISNULL(@sTotalChipOAmt, 0) AS NUMERIC(18,4)),wTotalIOUAmt	=	ISNULL(@sTotalIOUAmt, 0) ,
        @sShiftCHipOInAmt	AS wShiftChipOInAmt,@sShiftCHipOOutAmt	AS wShiftChipOOutAmt, @sShiftIOUInAmt AS wShiftIOUInAmt,
        @sShiftIOUOutAmt	AS wShiftIOUOutAmt,@sShiftRollingAmt	AS wShiftRollingAmt,e.RowID,e.wBalToBeSettledAmt,
		e.wCageCodeIn,e.wCashAmt,e.wCashChipAmt,e.wCompNo, e.wCageCodeIn, e.wCurrCode,e.wDate,e.wFxRate,e.wLineGrp,e.wNNChipAmt,
		e.wNNChipForeignAmt,e.wPromissoryNoteAmt,e.wShift,e.wType,e.wUpdBy,e.wUpdDt,@sExcludeAgentCodeIn AS wExcludeAgentCodeIn
	FROM 
    	cteAllCounterBalAudit as e
    WHERE 
    	e.wCompNo = @pCompNo 
    AND 
    	e.wCageCodeIn = @pCageCodeIn 
    AND 
    	e.wDate = @pDate
    AND 
    	e.wShift = ISNULL(@pShift,3) 
    AND 
    	e.wLineGrp = @pLineGrp
	AND 
		e.wType = 'B'
	ORDER BY
		e.wCompNo, e.wCageCodeIn
    PRINT @pShift

	IF OBJECT_ID('tempdb..#sExcludeAgentCodeIn') IS NOT NULL
		DROP TABLE #sExcludeAgentCodeIn
END


GO

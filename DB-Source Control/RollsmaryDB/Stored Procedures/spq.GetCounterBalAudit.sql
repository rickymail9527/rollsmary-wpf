SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCounterBalAudit]
  --2019-09-29 fix 查詢報錯bug, 查mCompanyLineGrp,加上條件wCageCodeIn,否則會有多個記錄
	@pCompNo	INT,
	@pCageCodeIn VARCHAR(14),
	@pDate		DATE,
	@pShift		VARCHAR(1),
	@pLineGrp	NVARCHAR(10),
	@pUpdBy		BIGINT
AS
	SET NOCOUNT ON;
	SET FMTONLY OFF;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

    SET @pShift = 3; 
    
    DECLARE 
    	@sAuditRowID					BIGINT = 0,
		@sCounterExcludeLineGrp			NVARCHAR(MAX),
		@sPeriodCodeIn					VARCHAR(14),
		@sYearMth						VARCHAR(6),
        @sTotalChipBAmt					NUMERIC(18,4),
        @sTotalChipIAmt					NUMERIC(18,4),
        @sTotalIOUAmt					NUMERIC(18,4),
        @sTotalSIOUCAmt					NUMERIC(18,4),
        @sTotalMonthlyInterestAmt		NUMERIC(18,6),
        @sTotalCapitalAmt				NUMERIC(18,6),
        @sTotalFreezeAmt				NUMERIC(18,6),
        @sTotalYellowAmt				NUMERIC(18,6),
        
		@sShiftCHipIInAmt				NUMERIC(18,4),
        @sShiftCHipIOutAmt				NUMERIC(18,4),
        @sShiftCHipBInAmt				NUMERIC(18,4),
        @sShiftCHipBOutAmt				NUMERIC(18,4),
        @sShiftIOUInAmt					NUMERIC(18,4),
        @sShiftIOUOutAmt				NUMERIC(18,4),
        @sShiftSIOUCInAmt				NUMERIC(18,4),
        @sShiftSIOUCOutAmt				NUMERIC(18,4),
        @sShiftRollingAmt				NUMERIC(18,4),
        @sShiftMonthlyInterestInAmt		NUMERIC(18,6),
        @sShiftMonthlyInterestOutAmt	NUMERIC(18,6),
        @sShiftCapitalInAmt				NUMERIC(18,6),
        @sShiftCapitalOutAmt			NUMERIC(18,6),
        @sShiftFreezeInAmt				NUMERIC(18,6),
        @sShiftFreezeOutAmt				NUMERIC(18,6),
        @sShiftYellowInAmt				NUMERIC(18,6),
        @sShiftYellowOutAmt				NUMERIC(18,6),
		@sFxRate						NUMERIC(12,6),
		@sCurrCode						VARCHAR(3)

/*
--For Silverlight edmx Model
 --   SELECT
 --       @sTotalChipBAmt		AS wTotalChipBAmt,
 --       @sTotalCHipIAmt		AS wTotalChipIAmt,
 --       @sTotalIOUAmt		AS wTotalIOUAmt,
        
	--	@sShiftCHipIInAmt	AS wShiftChipIInAmt,
 --       @sShiftCHipIOutAmt	AS wShiftChipIOutAmt,
 --       @sShiftCHipBInAmt	AS wShiftChipBInAmt,
 --       @sShiftCHipBOutAmt	AS wShiftChipBOutAmt,
 --       @sShiftIOUInAmt		AS wShiftIOUInAmt,
 --       @sShiftIOUOutAmt	AS wShiftIOUOutAmt,
 --       @sShiftRollingAmt	AS wShiftRollingAmt,
 --       *
	--FROM 
 --   	eCounterBalAudit 
 --   --WHERE 
 --   --	wCompNo = @pCompNo 
 --   --AND 
 --   --	wCageCodeIn = @pCageCodeIn 
 --   --AND 
 --   --	wDate = @pDate 
 --   --AND 
 --   --	wShift = ISNULL(@pShift,3) 
 --   --AND 
 --   --	wLineGrp = @pLineGrp
	SELECT
		@sTotalChipBAmt		AS wTotalChipBAmt,	
        @sTotalCHipIAmt		AS wTotalChipIAmt,
        @sTotalIOUAmt		AS wTotalIOUAmt,
		@sShiftCHipIInAmt	AS wShiftChipIInAmt,
        @sShiftCHipIOutAmt	AS wShiftChipIOutAmt,
        @sShiftCHipBInAmt	AS wShiftChipBInAmt,
        @sShiftCHipBOutAmt	AS wShiftChipBOutAmt,
        @sShiftIOUInAmt		AS wShiftIOUInAmt,
        @sShiftIOUOutAmt	AS wShiftIOUOutAmt,
        @sShiftRollingAmt	AS wShiftRollingAmt,

		@sShiftMonthlyInterestInAmt As wShiftCapitalMInAmt,
		@sShiftMonthlyInterestOutAmt As wShiftCapitalMOutAmt,
		@sShiftCapitalInAmt As wShiftCapitalInAmt,
		@sShiftCapitalOutAmt As wShiftCapitalOutAmt,
		@sShiftFreezeInAmt As wShiftFreezeInAmt,
		@sShiftFreezeOutAmt As wShiftFreezeOutAmt, 
		@sShiftYellowInAmt As wShiftYellowInAmt,
		@sShiftYellowOutAmt As wShiftYellowOutAmt,
		  *
	FROM 
    	eCounterBalAudit 


--End
	RETURN     
*/        

	SELECT @sCurrCode = wCurrCode FROM mCompany WITH (NOLOCK) WHERE wCompNo  = @pCompNo

	SET @sFxRate = isnull((Select top 1 wFxRate FROM dbo.fnGetCurrList(@sCurrCode, 'HKD', @sYearMth, '', '')), 0)

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(@pDate)
	
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheCounterBalAudit VARCHAR(1),
			@sUseArcheRollTran VARCHAR(1);

	SET @sTable = 'eCounterBalAudit';
	SET @sDateTime = @pDate ;
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheCounterBalAudit OUTPUT; 	

	SET @sTable = 'eRollTran';
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheRollTran OUTPUT; 	

	;WITH cteAllCounterBalAudit AS (
		SELECT RowID, wCompNo, wCageCodeIn, wDate, wShift, wLineGrp, wType FROM dbo.eCounterBalAudit AS ecba WITH (nolock)
		UNION ALL
		SELECT RowID, wCompNo, wCageCodeIn, wDate, wShift, wLineGrp, wType  FROM arch.vwCounterBalAudit AS vcba WITH (nolock) WHERE @sUseArcheCounterBalAudit = 'Y'
	)
    SELECT @sAuditRowID = MAX(RowID) FROM cteAllCounterBalAudit WHERE wCompNo = @pCompNo AND wCageCodeIn = @pCageCodeIn AND wDate = @pDate AND wShift = ISNULL(@pShift,3) AND wLineGrp = @pLineGrp AND ISNULL(wType,'A') = 'A'
    
    -- Create a new record
    IF (ISNULL(@sAuditRowID,0) = 0) BEGIN
    	INSERT INTO
        	eCounterBalAudit(wCompNo, wCageCodeIn, wDate, wShift,wType, wLineGrp, wUpdBy,wCurrCode,wFxRate)
        VALUES
        	(@pCompNo, @pCageCodeIn, @pDate, ISNULL(@pShift,3),'A', @pLineGrp, @pUpdBy,@sCurrCode,@sFxRate)
            
        SET @sAuditRowID = @@IDENTITY
    END
    
    --Excluded LineGrp
	SELECT 
    	@sPeriodCodeIn = wPeriodCodeIn, 
        @sYearMth = wYear + wMonth 
    FROM 
    	mSettlePeriod WITH (NOLOCK) 
	WHERE 
    	wCompNo = @pCompNo 
    AND 
    	@pDate BETWEEN wStartDate AND wEndDate
        
	SET @sCounterExcludeLineGrp = ISNULL((SELECT wCounterExcludeLineGrp FROM mCompanyLineGrp WHERE wLineGrp = @pLineGrp AND wCompNo = @pCompNo AND wCageCodeIn = @pCageCodeIn AND (wEffectYearMth <= @sYearMth AND (wExpireYearMth='' OR wExpireYearMth>= @sYearMth))),'')
    
    --Excluded Agent
    --temp table method
    
	CREATE TABLE #sExcludeAgentCodeIn (
		wAgentCodeIn	VARCHAR(14)
        primary key (wAgentCodeIn)
	)

	IF (@pLineGrp = '') BEGIN
		IF (ISNULL(@sCounterExcludeLineGrp, '') != '') BEGIN
			INSERT INTO 
    			#sExcludeAgentCodeIn
			SELECT wAgentCodeIn FROM mAgent WITH (NOLOCK) WHERE wLineGrp IN (SELECT item FROM dbo.fnSplit(@sCounterExcludeLineGrp,','))
		END
    END
    ELSE BEGIN
			INSERT INTO 
    			#sExcludeAgentCodeIn
			SELECT wAgentCodeIn FROM mAgent WITH (NOLOCK) WHERE ISNULL(wLineGrp,'') != @pLineGrp
    END

    --PRINT @pLIneGrp
	--SELECT * FROM #sExcludeAgentCodeIn ORDER BY wAgentCodeIn
	--RETURN
	-- Daily Operation for now
	SET @pShift = NULL
    
    -- 總大薄, 總存款
	;WITH cteAllChipTran AS (
		SELECT RowID, wType, wTranType, wCashChip, wNNChip, wDate, wShift, wAgentCodeIn, wCompNo, wCageCodeIn FROM dbo.eChipTran AS ect WITH (nolock)
		UNION ALL
		SELECT RowID, wType, wTranType, wCashChip, wNNChip, wDate, wShift, wAgentCodeIn, wCompNo, wCageCodeIn FROM arch.vwChipTran AS vct WITH (nolock) 
	)
	SELECT
		@sTotalChipBAmt = SUM((CASE WHEN wType = 'B' THEN  ROUND(wCashChip + wNNChip, 2) ELSE 0 END) * (CASE WHEN wTranType = 'CS' THEN 1 ELSE -1 END)),
        @sTotalChipIAmt = SUM((CASE WHEN wType = 'I' THEN  ROUND(wCashChip + wNNChip, 2) ELSE 0 END) * (CASE WHEN wTranType = 'CS' THEN 1 ELSE -1 END)),
        @sShiftChipBInAmt = SUM(CASE WHEN wType='B' AND wTranType='CS' AND wDate=@pDate AND (@pShift IS NULL OR wShift=@pShift) THEN (wCashChip + wNNChip) ELSE 0 END),
        @sShiftChipBOutAmt = SUM(CASE WHEN wType='B' AND wTranType='CR' AND wDate=@pDate AND (@pShift IS NULL OR wShift=@pShift) THEN (wCashChip + wNNChip) ELSE 0 END),
        @sShiftChipIInAmt = SUM(CASE WHEN wType='I' AND wTranType='CS' AND wDate=@pDate AND (@pShift IS NULL OR wShift=@pShift) THEN (wCashChip + wNNChip) ELSE 0 END),
        @sShiftChipIOutAmt = SUM(CASE WHEN wType='I' AND wTranType='CR' AND wDate=@pDate AND (@pShift IS NULL OR wShift=@pShift) THEN (wCashChip + wNNChip) ELSE 0 END)
	FROM 
		cteAllChipTran ct WITH (NOLOCK)
	WHERE
    	ct.wAgentCodeIn NOT IN (SELECT wAgentCOdeIn FROM #sExcludeAgentCodeIn)
    AND
		wCompNo = @pCompNo
	AND
		wCageCodeIn = @pCageCodeIn
	AND
		(wDate<@pDate OR (wDate = @pDate AND (@pShift IS NULL OR wShift<=@pShift)))
    
    -- 月息單, 股本存卡, 食貨存卡, 凍M 存卡
	;WITH cteAllCapitalTran AS (
		SELECT RowID, wType, wTranType, wDate, wShift, wAmount, wAgentCodeIn, wCompNo, wCageCodeIn 
		FROM dbo.eCapitalTran AS ect WITH (nolock)
		UNION ALL
		SELECT RowID, wType, wTranType, wDate, wShift, wAmount, wAgentCodeIn, wCompNo, wCageCodeIn  
		FROM arch.vwCapitalTran AS vct WITH (nolock)
	)
	SELECT
		@sTotalMonthlyInterestAmt = SUM((CASE WHEN wType = 'M' THEN wAmount ELSE 0 END) * (CASE WHEN wTranType = 'CS' THEN 1 ELSE -1 END)),
        @sTotalCapitalAmt = SUM((CASE WHEN wType = 'S' THEN wAmount ELSE 0 END) * (CASE WHEN wTranType = 'CS' THEN 1 ELSE -1 END)),
        @sTotalFreezeAmt = SUM((CASE WHEN wType = 'F' THEN wAmount ELSE 0 END) * (CASE WHEN wTranType = 'CS' THEN 1 ELSE -1 END)),
        @sTotalYellowAmt = SUM((CASE WHEN wType = 'Y' THEN wAmount ELSE 0 END) * (CASE WHEN wTranType = 'CS' THEN 1 ELSE -1 END)),
        
        @sShiftMonthlyInterestInAmt = SUM(CASE WHEN wType='M' AND wTranType='CS' AND wDate=@pDate AND (@pShift IS NULL OR wShift=@pShift) THEN wAmount ELSE 0 END),
        @sShiftMonthlyInterestOutAmt = SUM(CASE WHEN wType='M' AND wTranType='CR' AND wDate=@pDate AND (@pShift IS NULL OR wShift=@pShift) THEN wAmount ELSE 0 END),
        @sShiftCapitalInAmt = SUM(CASE WHEN wType='S' AND wTranType='CS' AND wDate=@pDate AND (@pShift IS NULL OR wShift=@pShift) THEN wAmount ELSE 0 END),
        @sShiftCapitalOutAmt = SUM(CASE WHEN wType='S' AND wTranType='CR' AND wDate=@pDate AND (@pShift IS NULL OR wShift=@pShift) THEN wAmount ELSE 0 END),
        @sShiftFreezeInAmt = SUM(CASE WHEN wType='F' AND wTranType='CS' AND wDate=@pDate AND (@pShift IS NULL OR wShift=@pShift) THEN wAmount ELSE 0 END),
        @sShiftFreezeOutAmt = SUM(CASE WHEN wType='F' AND wTranType='CR' AND wDate=@pDate AND (@pShift IS NULL OR wShift=@pShift) THEN wAmount ELSE 0 END),
        @sShiftYellowInAmt = SUM(CASE WHEN wType='Y' AND wTranType='CS' AND wDate=@pDate AND (@pShift IS NULL OR wShift=@pShift) THEN wAmount ELSE 0 END),
        @sShiftYellowOutAmt = SUM(CASE WHEN wType='Y' AND wTranType='CR' AND wDate=@pDate AND (@pShift IS NULL OR wShift=@pShift) THEN wAmount ELSE 0 END)
	FROM
    	cteAllCapitalTran ct WITH (NOLOCK) 
	WHERE
    	ct.wAgentCodeIn NOT IN (SELECT wAgentCOdeIn FROM #sExcludeAgentCodeIn)
    AND
		wCompNo = @pCompNo
	AND
		wCageCodeIn = @pCageCodeIn
	AND
		(wDate<@pDate OR (wDate = @pDate AND (@pShift IS NULL OR wShift<=@pShift)))
    
    -- 總貸款
     ;WITH cteAllIOUTran AS (
		  SELECT RowID, wAmount, wTranType, wDate, wShift, wAgentCodeIn, wCompNo, wCageCodeIn FROM dbo.eIOUTran AS eit WITH (NOLOCK)
		  UNION ALL
		  SELECT RowID, wAmount, wTranType, wDate, wShift, wAgentCodeIn, wCompNo, wCageCodeIn FROM arch.vwIOUTran AS vit WITH (NOLOCK)
	)
	SELECT
		@sTotalIOUAmt = SUM(wAmount * (CASE WHEN wTranType IN ('SO','IO','CIO','PO') THEN 1 ELSE -1 END)),
        @sShiftIOUInAmt = SUM(CASE WHEN wDate = @pDate AND (@pShift IS NULL OR wShift=@pShift) AND wTranType IN ('SO','IO','CIO','PO') THEN wAmount ELSE 0 END),
        @sShiftIOUOutAmt = SUM(CASE WHEN wDate = @pDate AND (@pShift IS NULL OR wShift=@pShift) AND wTranType IN ('SR','IR','CIR','PR') THEN wAmount ELSE 0 END)
	FROM 
		cteAllIOUTran iou
	WHERE
    	iou.wAgentCodeIn NOT IN (SELECT wAgentCOdeIn FROM #sExcludeAgentCodeIn)
    AND
		wCompNo = @pCompNo
	AND
		wCageCodeIn = @pCageCodeIn
	AND
		(wDate<@pDate OR (wDate = @pDate AND (@pShift IS NULL OR wShift<=@pShift)))

	-- 現金借貸
	--SELECT
	--	@sTotalSIOUCAmt = SUM(wAmount * (CASE WHEN RIGHT(wTranType, 1) = 'O' THEN 1 ELSE -1 END)),
 --       @sShiftSIOUCInAmt = SUM(CASE WHEN wDate = @pDate AND (@pShift IS NULL OR wShift=@pShift) AND RIGHT(wTranType, 1) = 'O' THEN wAmount ELSE 0 END),
 --       @sShiftSIOUCOutAmt = SUM(CASE WHEN wDate = @pDate AND (@pShift IS NULL OR wShift=@pShift) AND RIGHT(wTranType, 1) = 'R' THEN wAmount ELSE 0 END)
	--FROM 
	--	eSpecialIOUTran siou WITH (NOLOCK)
	--WHERE
 --   	wAgentCodeIn NOT IN (SELECT wAgentCOdeIn FROM #sExcludeAgentCodeIn)
 --   AND
 --   	wType = 'C'
 --   AND
	--	wCompNo = @pCompNo
	--AND
	--	wCageCodeIn = @pCageCodeIn
	--AND
	--	(wDate<@pDate OR (wDate = @pDate AND (@pShift IS NULL OR wShift<=@pShift)))

	-- 轉碼

	;With cteAllRollTran AS
	(
		Select RowID, wTranNo, wShowType from arch.vwRollTran WITH (nolock) WHERE @sUseArcheRollTran = 'Y'
		UNION ALL
		Select RowID, wTranNo, wShowType from dbo.eRollTran WITH (nolock)
	), cteAllRollTranDtl AS
	(
		Select RowID, wAgentCodeIn, wTranNo, wRolling, wCompNo, wDate, wShift from arch.vwRollTranDtl WITH (nolock) WHERE @sUseArcheRollTran = 'Y'
		UNION ALL
		Select RowID, wAgentCodeIn, wTranNo, wRolling, wCompNo, wDate, wShift from dbo.eRollTranDtl WITH (nolock)
	)
    SELECT
    	@sShiftRollingAmt = SUM(rtd.wRolling)
    FROM
    	cteAllRollTranDtl rtd WITH (NOLOCK)
	INNER JOIN
		cteAllRollTran rt WITH (NOLOCK) ON rt.wTranNo = rtd.wTranNo
	WHERE
    	rtd.wAgentCodeIn NOT IN (SELECT wAgentCOdeIn FROM #sExcludeAgentCodeIn)
    AND
    	rtd.wCompNo = @pCompNo
    AND
		(rtd.wDate = @pDate AND (@pShift IS NULL OR rtd.wShift<=@pShift))
	AND
		ISNULL(rt.wShowType,'') in ('','BX','E')
    
	;WITH cteAllCounterBalAudit AS (
		SELECT RowID, wCompNo, wCageCodeIn, wDate, wShift, wLineGrp, wType  FROM dbo.eCounterBalAudit AS ecba WITH (nolock)
		UNION ALL
		SELECT RowID, wCompNo, wCageCodeIn, wDate, wShift, wLineGrp, wType  FROM arch.vwCounterBalAudit AS vcba WITH (nolock) WHERE @sUseArcheCounterBalAudit = 'Y'
	)   
    SELECT
        wTotalChipBAmt	=	CAST(ISNULL(@sTotalChipBAmt, 0) + 
        					ISNULL(@sTotalCapitalAmt, 0) + 
                            ISNULL(@sTotalFreezeAmt, 0) + 
                            ISNULL(@sTotalYellowAmt, 0) AS NUMERIC(18,4)),
        wTotalChipIAmt	=	CAST(ISNULL(@sTotalChipIAmt,0) + ISNULL(@sTotalMonthlyInterestAmt,0) AS NUMERIC(18,4)),
        wTotalIOUAmt	=	ISNULL(@sTotalIOUAmt,0),
        
		@sShiftCHipIInAmt	AS wShiftChipIInAmt,
        @sShiftCHipIOutAmt	AS wShiftChipIOutAmt,
        @sShiftCHipBInAmt	AS wShiftChipBInAmt,
        @sShiftCHipBOutAmt	AS wShiftChipBOutAmt,
        @sShiftIOUInAmt		AS wShiftIOUInAmt,
        @sShiftIOUOutAmt	AS wShiftIOUOutAmt,
        @sShiftRollingAmt	AS wShiftRollingAmt,

		@sShiftMonthlyInterestInAmt As wShiftCapitalMInAmt,
		@sShiftMonthlyInterestOutAmt As wShiftCapitalMOutAmt,
		@sShiftCapitalInAmt As wShiftCapitalInAmt,
		@sShiftCapitalOutAmt As wShiftCapitalOutAmt,
		@sShiftFreezeInAmt As wShiftFreezeInAmt,
		@sShiftFreezeOutAmt As wShiftFreezeOutAmt, 
		@sShiftYellowInAmt As wShiftYellowInAmt,
		@sShiftYellowOutAmt As wShiftYellowOutAmt,
        *
	FROM 
    	cteAllCounterBalAudit cb WITH (NOLOCK)
    WHERE 
    	cb.wCompNo = @pCompNo 
    AND 
    	cb.wCageCodeIn = @pCageCodeIn 
    AND 
    	cb.wDate = @pDate 
    AND 
    	cb.wShift = ISNULL(@pShift,3) 
    AND 
    	(cb.wLineGrp = @pLineGrp)
	AND
		ISNULL(cb.wType,'A') ='A'
	ORDER BY
		cb.wCompNo

	IF OBJECT_ID('tempdb..#sExcludeAgentCodeIn') IS NOT NULL
		DROP TABLE #sExcludeAgentCodeIn

	IF OBJECT_ID('tempdb..#sFilAgentCodeIn') IS NOT NULL
		DROP TABLE #sFilAgentCodeIn


RETURN 0







GO

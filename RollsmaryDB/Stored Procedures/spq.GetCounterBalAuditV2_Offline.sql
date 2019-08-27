SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetCounterBalAuditV2_Offline]
(
	/*
		版面: 第三更 帳房日結表
		大薄+存款+貸款 = 現金+外館碼+現金碼+泥碼+本票+掛數

		exec dbo.spqGetCounterBalAuditV2 21, '2100000001', '2013-01-30', '0', '', ''
		exec dbo.spqGetCounterBalAuditV2 30, '3000000001', '2012-06-20', '3', '', '1000000251', 'PHP'
		exec dbo.spqGetCounterBalAuditV2 10, '1000000001', '2014/10/28', '3', '', '1000000251', 'HKD'
	*/
	@pCompNo	INT,
	@pCageCodeIn VARCHAR(14),
	@pDate		DATETIME2(6),
	@pShift		VARCHAR(1),
	@pLineGrp	NVARCHAR(10),
    @pUpdBy		BIGINT,
	@pCurrCode	VARCHAR(3)
)
AS
BEGIN
	SET NOCOUNT ON;
	SET FMTONLY OFF;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
    
--    IF (@pLineGrp IS NULL) RETURN;
    -- Only Shift 3 use this at the moment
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
		@sTotalCapitalGAmt				NUMERIC(18,6),
        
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
	    @sShiftCapitalGInAmt			NUMERIC(18,6),
        @sShiftCapitalGOutAmt			NUMERIC(18,6),
		@sFxRate						NUMERIC(12,6),
		@sCurrCode						VARCHAR(3)
	DECLARE 
		@sTotalCustCashDeposite			NUMERIC(18, 4),
		@sShiftCustChipBInAmt			NUMERIC(18,4),
        @sShiftCustChipBOutAmt			NUMERIC(18,4)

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
		@sShiftCapitalGInAmt As wShiftCapitalGInAmt,
		@sShiftCapitalGOutAmt As wShiftCapitalGOutAmt,
		@sShiftCustChipBInAmt AS wShiftCustChipBInAmt,
		@sShiftCustChipBOutAmt as wShiftCustChipBOutAmt,
		  *
	FROM 
    	eCounterBalAudit 


--End
	RETURN     
 --*/  

	SELECT @sCurrCode = wCurrCode FROM RollsMary.dbo.mCompany WITH (NOLOCK) WHERE wCompNo  = @pCompNo

	-- Update CurrCode
	IF @pCurrCode != ''
	BEGIN
		SET @sCurrCode = @pCurrCode
	END

	IF ((SELECT COUNT(*) FROM RollsMary_Offline.dbo.mSettlePeriod WITH (NOLOCK) WHERE wCompNo = @pCompNo AND wCageCodeIn = @pCageCodeIn AND @pDate BETWEEN wStartDate AND wEndDate) > 0)
		BEGIN
			SELECT 
    			@sPeriodCodeIn = wPeriodCodeIn, 
				@sYearMth = wYear + wMonth 
			FROM 
    			RollsMary_Offline.dbo.mSettlePeriod WITH (NOLOCK) 
			WHERE 
    			wCompNo = @pCompNo 
			AND 
				wCageCodeIn = @pCageCodeIn
			AND 
    			@pDate BETWEEN wStartDate AND wEndDate	    
		END
	ELSE
		BEGIN
			SELECT 
    			@sPeriodCodeIn = wPeriodCodeIn, 
				@sYearMth = wYear + wMonth 
			FROM 
    			RollsMary.dbo.mSettlePeriod WITH (NOLOCK) 
			WHERE 
    			wCompNo = @pCompNo 
			AND 
				wCageCodeIn = @pCageCodeIn
			AND 
    			@pDate BETWEEN wStartDate AND wEndDate	    
		END

	SET @sFxRate = isnull((Select top 1 wFxRate FROM RollsMary.dbo.fnGetCurrList(@sCurrCode, 'HKD', @sYearMth, '', '')), 0)

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = RollsMary.dbo.fnGetUseArch(@pDate)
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
		SELECT RowID, wCompNo, wCageCodeIn, wDate, wShift, wLineGrp, wType, wCurrCode FROM RollsMary.dbo.eCounterBalAudit AS ecba WITH (nolock)
		UNION ALL
		SELECT RowID, wCompNo, wCageCodeIn, wDate, wShift, wLineGrp, wType, wCurrCode  FROM RollsMary.arch.vwCounterBalAudit AS vcba WITH (nolock) WHERE @sUseArcheCounterBalAudit = 'Y'
		UNION ALL
		SELECT RowID, wCompNo, wCageCodeIn, wDate, wShift, wLineGrp, wType, wCurrCode FROM RollsMary_Offline.dbo.eCounterBalAudit AS ecba WITH (nolock)
		UNION ALL
		SELECT RowID, wCompNo, wCageCodeIn, wDate, wShift, wLineGrp, wType, wCurrCode  FROM RollsMary_Offline.arch.vwCounterBalAudit AS vcba WITH (nolock) WHERE @sUseArcheCounterBalAudit = 'Y'
	)
    SELECT @sAuditRowID = MAX(RowID) FROM cteAllCounterBalAudit WHERE wCompNo = @pCompNo AND wCageCodeIn = @pCageCodeIn AND wDate = @pDate AND wShift = ISNULL(@pShift,3) AND wLineGrp = @pLineGrp AND wCurrCode = @sCurrCode AND ISNULL(wType,'A') = 'A'
    
    -- Create a new record
    IF (ISNULL(@sAuditRowID,0) = 0) BEGIN
    	INSERT INTO
        	RollsMary_Offline.dbo.eCounterBalAudit(wCompNo, wCageCodeIn, wDate, wShift,wType, wLineGrp, wUpdBy,wCurrCode,wFxRate)
        VALUES
        	(@pCompNo, @pCageCodeIn, @pDate, ISNULL(@pShift,3),'A', @pLineGrp, @pUpdBy,@sCurrCode,@sFxRate)
            
        SET @sAuditRowID = @@IDENTITY
    END
    
    --Excluded LineGrp       
	SET @sCounterExcludeLineGrp = ISNULL((SELECT wCounterExcludeLineGrp FROM RollsMary_Offline.dbo.mCompanyLineGrp 
						WHERE wLineGrp = @pLineGrp AND wCompNo = @pCompNo AND wCageCodeIn = @pCageCodeIn AND (wEffectYearMth <= @sYearMth AND (wExpireYearMth='' OR wExpireYearMth>= @sYearMth))),'')
    
    --Excluded Agent
    --temp table method
    
	CREATE TABLE #sExcludeAgentCodeIn (
		wAgentCodeIn	NVARCHAR(20)
        primary key (wAgentCodeIn)
	)

	IF (@pLineGrp = '') BEGIN
		IF (ISNULL(@sCounterExcludeLineGrp, '') != '') BEGIN
			INSERT INTO 
    			#sExcludeAgentCodeIn
			SELECT wAgentCodeIn 
				FROM RollsMary.dbo.mAgent ag WITH (NOLOCK) 
				INNER JOIN (SELECT item as wLineGrp FROM RollsMary.dbo.fnSplit(@sCounterExcludeLineGrp,',')) as ex on ex.wLineGrp In (ag.wLineGrp, ag.wViewGrp)
				--WHERE wLineGrp IN (SELECT item FROM dbo.fnSplit(@sCounterExcludeLineGrp,','))
				--		Or wViewGrp IN (SELECT item FROM dbo.fnSplit(@sCounterExcludeLineGrp,','))	
		END
    END
    ELSE BEGIN
			INSERT INTO 
    			#sExcludeAgentCodeIn
			SELECT wAgentCodeIn FROM RollsMary.dbo.mAgent WITH (NOLOCK) 
				WHERE ISNULL(wLineGrp,'') != @pLineGrp AND ISNULL(wViewGrp,'') != @pLineGrp
    END

    --PRINT @pLIneGrp
	--SELECT * FROM #sExcludeAgentCodeIn ORDER BY wAgentCodeIn
	--RETURN
	-- Daily Operation for now
	SET @pShift = NULL

    -- 總大薄, 總存款
	;WITH cteAllWriteChipTran AS (
		SELECT RowID, wType, wTranType, wCashChip, wNNChip, wDate, wShift, wAgentCodeIn, wCompNo, wCageCodeIn, wCurrCode FROM RollsMary_Offline.dbo.eChipTran AS ect WITH (nolock)
	), cteAllReadChipTran AS (
		SELECT ect.RowID, ect.wType, ect.wTranType, ect.wCashChip, ect.wNNChip, ect.wDate, ect.wShift, ect.wAgentCodeIn, ect.wCompNo, ect.wCageCodeIn, ect.wCurrCode FROM RollsMary.dbo.eChipTran AS ect WITH (nolock)
		LEFT JOIN cteAllWriteChipTran wct ON wct.RowID = ect.RowID
		WHERE wct.RowID IS NULL
	), cteAllChipTran AS (
		SELECT RowID, wType, wTranType, wCashChip, wNNChip, wDate, wShift, wAgentCodeIn, wCompNo, wCageCodeIn, wCurrCode FROM cteAllWriteChipTran
		UNION ALL
		SELECT RowID, wType, wTranType, wCashChip, wNNChip, wDate, wShift, wAgentCodeIn, wCompNo, wCageCodeIn, wCurrCode FROM cteAllReadChipTran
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
		Left Join #sExcludeAgentCodeIn ea on ea.wAgentCodeIn = ct.wAgentCodeIn
	WHERE
    	--ct.wAgentCodeIn NOT IN (SELECT wAgentCOdeIn FROM #sExcludeAgentCodeIn)
		ea.wAgentCodeIn IS NULL
    AND
		wCompNo = @pCompNo
	AND
		wCageCodeIn = @pCageCodeIn
	AND
		(wDate<@pDate OR (wDate = @pDate AND (@pShift IS NULL OR wShift<=@pShift)))
	AND 
		(wCurrCode = @sCurrCode OR @pCurrCode = '')

    --- 客人 Cash Deposite
	;WITH cteAllCustomerChipTran AS
	(
		SELECT RowID, wAgentCodeIn, wType, wTranType, wDate, wShift, wCashChip, wCompNo, wCageCodeIn, wCurrCode
		FROM RollsMary.dbo.eCustomerChipTran AS ecct
		UNION
		SELECT RowID, wAgentCodeIn, wType, wTranType, wDate, wShift, wCashChip, wCompNo, wCageCodeIn, wCurrCode 
		FROM RollsMary.arch.vwCustomerChipTran AS vcct
	)
	SELECT
		@sTotalCustCashDeposite = SUM((CASE WHEN wType = 'TB' THEN wCashChip ELSE 0 END) * (CASE WHEN wTranType = 'CS' THEN 1 ELSE -1 END)),
		@sShiftCustChipBInAmt = SUM(CASE WHEN wType='TB' AND wTranType='CS' AND wDate=@pDate AND (@pShift IS NULL OR wShift=@pShift) THEN (wCashChip) ELSE 0 END),
        @sShiftCustChipBOutAmt = SUM(CASE WHEN wType='TB' AND wTranType='CR' AND wDate=@pDate AND (@pShift IS NULL OR wShift=@pShift) THEN (wCashChip) ELSE 0 END)
	FROM 
		cteAllCustomerChipTran ecct WITH (NOLOCK)
		Left Join #sExcludeAgentCodeIn ea on ea.wAgentCodeIn = ecct.wAgentCodeIn
	WHERE
    	--ecct.wAgentCodeIn NOT IN (SELECT wAgentCOdeIn FROM #sExcludeAgentCodeIn)
		ea.wAgentCodeIn IS NULL
    AND
		ecct.wCompNo = @pCompNo
	AND
		ecct.wCageCodeIn = @pCageCodeIn
	AND
		(ecct.wDate<@pDate OR (ecct.wDate = @pDate AND (@pShift IS NULL OR ecct.wShift<=@pShift)))
	AND 
		(ecct.wCurrCode = @sCurrCode OR @pCurrCode = '')

    -- 月息單, 股本存卡, 食貨存卡, 凍M 存卡
	;WITH cteAllCapitalTran AS (
		SELECT RowID, wType, wTranType, wDate, wShift, wAmount, wAgentCodeIn, wCompNo, wCageCodeIn, wCurrCode
		FROM RollsMary.dbo.eCapitalTran AS ect WITH (nolock)
		UNION ALL
		SELECT RowID, wType, wTranType, wDate, wShift, wAmount, wAgentCodeIn, wCompNo, wCageCodeIn, wCurrCode  
		FROM RollsMary.arch.vwCapitalTran AS vct WITH (nolock)
	)
	SELECT
		@sTotalMonthlyInterestAmt = SUM((CASE WHEN wType = 'M' THEN wAmount ELSE 0 END) * (CASE WHEN wTranType = 'CS' THEN 1 ELSE -1 END)),
        @sTotalCapitalAmt = SUM((CASE WHEN wType = 'S' THEN wAmount ELSE 0 END) * (CASE WHEN wTranType = 'CS' THEN 1 ELSE -1 END))
						  + SUM((CASE WHEN wType = 'C' THEN wAmount ELSE 0 END) * (CASE WHEN wTranType = 'CS' THEN 1 ELSE -1 END)),
        @sTotalFreezeAmt = SUM((CASE WHEN wType = 'F' THEN wAmount ELSE 0 END) * (CASE WHEN wTranType = 'CS' THEN 1 ELSE -1 END)),
        @sTotalYellowAmt = SUM((CASE WHEN wType = 'Y' THEN wAmount ELSE 0 END) * (CASE WHEN wTranType = 'CS' THEN 1 ELSE -1 END)),
		@sTotalCapitalGAmt = SUM((CASE WHEN wType = 'G' THEN wAmount ELSE 0 END) * (CASE WHEN wTranType = 'CS' THEN 1 ELSE -1 END)),

        
        @sShiftMonthlyInterestInAmt = SUM(CASE WHEN wType='M' AND wTranType='CS' AND wDate=@pDate AND (@pShift IS NULL OR wShift=@pShift) THEN wAmount ELSE 0 END),
        @sShiftMonthlyInterestOutAmt = SUM(CASE WHEN wType='M' AND wTranType='CR' AND wDate=@pDate AND (@pShift IS NULL OR wShift=@pShift) THEN wAmount ELSE 0 END),
        @sShiftCapitalInAmt = SUM(CASE WHEN wType='S' AND wTranType='CS' AND wDate=@pDate AND (@pShift IS NULL OR wShift=@pShift) THEN wAmount ELSE 0 END)
							+ SUM(CASE WHEN wType='C' AND wTranType='CS' AND wDate=@pDate AND (@pShift IS NULL OR wShift=@pShift) THEN wAmount ELSE 0 END),
        @sShiftCapitalOutAmt = SUM(CASE WHEN wType='S' AND wTranType='CR' AND wDate=@pDate AND (@pShift IS NULL OR wShift=@pShift) THEN wAmount ELSE 0 END)
							+ SUM(CASE WHEN wType='C' AND wTranType='CR' AND wDate=@pDate AND (@pShift IS NULL OR wShift=@pShift) THEN wAmount ELSE 0 END),
        @sShiftFreezeInAmt = SUM(CASE WHEN wType='F' AND wTranType='CS' AND wDate=@pDate AND (@pShift IS NULL OR wShift=@pShift) THEN wAmount ELSE 0 END),
        @sShiftFreezeOutAmt = SUM(CASE WHEN wType='F' AND wTranType='CR' AND wDate=@pDate AND (@pShift IS NULL OR wShift=@pShift) THEN wAmount ELSE 0 END),
        @sShiftYellowInAmt = SUM(CASE WHEN wType='Y' AND wTranType='CS' AND wDate=@pDate AND (@pShift IS NULL OR wShift=@pShift) THEN wAmount ELSE 0 END),
        @sShiftYellowOutAmt = SUM(CASE WHEN wType='Y' AND wTranType='CR' AND wDate=@pDate AND (@pShift IS NULL OR wShift=@pShift) THEN wAmount ELSE 0 END),
		@sShiftCapitalGInAmt = SUM(CASE WHEN wType='G' AND wTranType='CS' AND wDate=@pDate AND (@pShift IS NULL OR wShift=@pShift) THEN wAmount ELSE 0 END),
        @sShiftCapitalGOutAmt = SUM(CASE WHEN wType='G' AND wTranType='CR' AND wDate=@pDate AND (@pShift IS NULL OR wShift=@pShift) THEN wAmount ELSE 0 END)
	FROM
    	cteAllCapitalTran ct WITH (NOLOCK) 
		Left Join #sExcludeAgentCodeIn ea on ea.wAgentCodeIn = ct.wAgentCodeIn
	WHERE
    	--ct.wAgentCodeIn NOT IN (SELECT wAgentCOdeIn FROM #sExcludeAgentCodeIn)
		ea.wAgentCodeIn IS NULL
    AND
		wCompNo = @pCompNo
	AND
		wCageCodeIn = @pCageCodeIn
	AND
		(wDate<@pDate OR (wDate = @pDate AND (@pShift IS NULL OR wShift<=@pShift)))
    AND 
		(wCurrCode = @sCurrCode OR @pCurrCode = '')

    -- 總貸款
     ;WITH cteAllIOUTran AS (
		  SELECT RowID, wAmount, wTranType, wDate, wShift, wAgentCodeIn, wCompNo, wCageCodeIn, wCurrCode FROM RollsMary.dbo.eIOUTran AS eit WITH (NOLOCK)
		  UNION ALL
		  SELECT RowID, wAmount, wTranType, wDate, wShift, wAgentCodeIn, wCompNo, wCageCodeIn, wCurrCode FROM RollsMary.arch.vwIOUTran AS vit WITH (NOLOCK)
	)
	SELECT
		@sTotalIOUAmt = SUM(wAmount * (CASE WHEN wTranType IN ('SO','IO','CIO','PO') THEN 1 ELSE -1 END)),
        @sShiftIOUInAmt = SUM(CASE WHEN wDate = @pDate AND (@pShift IS NULL OR wShift=@pShift) AND wTranType IN ('SO','IO','CIO','PO') THEN wAmount ELSE 0 END),
        @sShiftIOUOutAmt = SUM(CASE WHEN wDate = @pDate AND (@pShift IS NULL OR wShift=@pShift) AND wTranType IN ('SR','IR','CIR','PR') THEN wAmount ELSE 0 END)
	FROM 
		cteAllIOUTran iou
		Left Join #sExcludeAgentCodeIn ea on ea.wAgentCodeIn = iou.wAgentCodeIn
	WHERE
    	--iou.wAgentCodeIn NOT IN (SELECT wAgentCOdeIn FROM #sExcludeAgentCodeIn)
		ea.wAgentCodeIn IS NULL
    AND
		wCompNo = @pCompNo
	AND
		wCageCodeIn = @pCageCodeIn
	AND
		(wDate<@pDate OR (wDate = @pDate AND (@pShift IS NULL OR wShift<=@pShift)))
	AND 
		(wCurrCode = @sCurrCode OR @pCurrCode = '')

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

	;With cteAllWriteRollTran AS
	(
		Select RowID, wAgentCodeIn, wTranNo, wShowType from RollsMary_Offline.arch.vwRollTran WITH (nolock) WHERE @sUseArcheRollTran = 'Y'
		UNION ALL
		Select RowID, wAgentCodeIn, wTranNo, wShowType from RollsMary_Offline.dbo.eRollTran WITH (nolock)
	),  cteAllReadRollTran AS
	(
		Select vrt.RowID, vrt.wAgentCodeIn, vrt.wTranNo, vrt.wShowType from RollsMary.arch.vwRollTran vrt WITH (nolock) 
		LEFT JOIN cteAllWriteRollTran wrt ON wrt.wTranNo = vrt.wTranNo
		WHERE wrt.wTranNo IS NULL
		AND @sUseArcheRollTran = 'Y'
		UNION ALL
		Select ert.RowID, ert.wAgentCodeIn, ert.wTranNo, ert.wShowType from RollsMary.dbo.eRollTran ert WITH (nolock)
		LEFT JOIN cteAllWriteRollTran wrt ON wrt.wTranNo = ert.wTranNo
		WHERE wrt.wTranNo IS NULL
	),  cteAllRollTran AS
	(
		Select RowID, wAgentCodeIn, wTranNo, wShowType from cteAllWriteRollTran
		UNION ALL
		Select RowID, wAgentCodeIn, wTranNo, wShowType from cteAllReadRollTran
	), cteAllRollTranDtl AS
	(
		Select RowID, wAgentCodeIn, wTranNo, wRolling, wCompNo, wDate, wShift, wCurrCode from RollsMary.arch.vwRollTranDtl WITH (nolock) WHERE @sUseArcheRollTran = 'Y'
		UNION ALL
		Select RowID, wAgentCodeIn, wTranNo, wRolling, wCompNo, wDate, wShift, wCurrCode from RollsMary.dbo.eRollTranDtl WITH (nolock)
		UNION ALL
		Select RowID, wAgentCodeIn, wTranNo, wRolling, wCompNo, wDate, wShift, wCurrCode from RollsMary_Offline.arch.vwRollTranDtl WITH (nolock) WHERE @sUseArcheRollTran = 'Y'
		UNION ALL
		Select RowID, wAgentCodeIn, wTranNo, wRolling, wCompNo, wDate, wShift, wCurrCode from RollsMary_Offline.dbo.eRollTranDtl WITH (nolock)        
	)
    SELECT
    	@sShiftRollingAmt = SUM(rtd.wRolling)
    FROM
    	cteAllRollTranDtl rtd WITH (NOLOCK)
	INNER JOIN
		cteAllRollTran rt ON rt.wTranNo = rtd.wTranNo
	Left Join #sExcludeAgentCodeIn ea on ea.wAgentCodeIn = rt.wAgentCodeIn
	WHERE
    	--rtd.wAgentCodeIn NOT IN (SELECT wAgentCOdeIn FROM #sExcludeAgentCodeIn)
		ea.wAgentCodeIn IS NULL
    AND
    	rtd.wCompNo = @pCompNo
    AND
		(rtd.wDate = @pDate AND (@pShift IS NULL OR rtd.wShift<=@pShift))
	AND 
		(rtd.wCurrCode = @sCurrCode OR @pCurrCode = '')
	AND 
		ISNULL(rt.wShowType,'') in ('','BX','E')
     
	;WITH cteAllCounterBalAudit AS (
		SELECT ecba.RowID, ecba.wCompNo, ecba.wCageCodeIn, ecba.wDate, ecba.wShift, ecba.wLineGrp, ecba.wCashAmt,
				ecba.wCashChipAmt, ecba.wNNChipAmt, ecba.wNNChipForeignAmt, ecba.wPromissoryNoteAmt, ecba.wBalToBeSettledAmt,
				ecba.wUpdBy, ecba.wUpdDt, ecba.wType, ecba.wCurrCode, ecba.wFxRate FROM RollsMary.dbo.eCounterBalAudit AS ecba WITH (NOLOCK)
		UNION ALL
		SELECT vcba.RowID, vcba.wCompNo, vcba.wCageCodeIn, vcba.wDate, vcba.wShift, vcba.wLineGrp, vcba.wCashAmt,
				vcba.wCashChipAmt, vcba.wNNChipAmt, vcba.wNNChipForeignAmt, vcba.wPromissoryNoteAmt, vcba.wBalToBeSettledAmt,
				vcba.wUpdBy, vcba.wUpdDt, vcba.wType, vcba.wCurrCode, vcba.wFxRate FROM RollsMary.arch.vwCounterBalAudit AS vcba WITH (NOLOCK) WHERE @sUseArcheCounterBalAudit = 'Y'
		UNION ALL
		SELECT ecba.RowID, ecba.wCompNo, ecba.wCageCodeIn, ecba.wDate, ecba.wShift, ecba.wLineGrp, ecba.wCashAmt,
				ecba.wCashChipAmt, ecba.wNNChipAmt, ecba.wNNChipForeignAmt, ecba.wPromissoryNoteAmt, ecba.wBalToBeSettledAmt,
				ecba.wUpdBy, ecba.wUpdDt, ecba.wType, ecba.wCurrCode, ecba.wFxRate FROM RollsMary_Offline.dbo.eCounterBalAudit AS ecba WITH (NOLOCK)
		UNION ALL
		SELECT vcba.RowID, vcba.wCompNo, vcba.wCageCodeIn, vcba.wDate, vcba.wShift, vcba.wLineGrp, vcba.wCashAmt,
				vcba.wCashChipAmt, vcba.wNNChipAmt, vcba.wNNChipForeignAmt, vcba.wPromissoryNoteAmt, vcba.wBalToBeSettledAmt,
				vcba.wUpdBy, vcba.wUpdDt, vcba.wType, vcba.wCurrCode, vcba.wFxRate FROM RollsMary_Offline.arch.vwCounterBalAudit AS vcba WITH (NOLOCK) WHERE @sUseArcheCounterBalAudit = 'Y'
	)
    SELECT
        wTotalChipBAmt	=	CAST(ISNULL(@sTotalChipBAmt, 0) + 
        					ISNULL(@sTotalCapitalAmt, 0) + 
                            ISNULL(@sTotalFreezeAmt, 0) + 
                            ISNULL(@sTotalYellowAmt, 0) +
							ISNULL(@sTotalCustCashDeposite, 0) + 
							ISNULL(@sTotalCapitalGAmt,0) AS NUMERIC(18,4)),
        wTotalChipIAmt	=	CAST(ISNULL(@sTotalChipIAmt,0) + ISNULL(@sTotalMonthlyInterestAmt,0) AS NUMERIC(18,4)),
        wTotalIOUAmt	=	ISNULL(@sTotalIOUAmt,0),
        
		@sShiftCHipIInAmt	AS wShiftChipIInAmt,
        @sShiftCHipIOutAmt	AS wShiftChipIOutAmt,
        @sShiftCHipBInAmt	AS wShiftChipBInAmt,
        @sShiftCHipBOutAmt	AS wShiftChipBOutAmt,
        @sShiftIOUInAmt		AS wShiftIOUInAmt,
        @sShiftIOUOutAmt	AS wShiftIOUOutAmt,
        @sShiftRollingAmt	AS wShiftRollingAmt,

		@sShiftMonthlyInterestInAmt AS wShiftCapitalMInAmt,
		@sShiftMonthlyInterestOutAmt AS wShiftCapitalMOutAmt,
		@sShiftCapitalInAmt AS wShiftCapitalInAmt,
		@sShiftCapitalOutAmt AS wShiftCapitalOutAmt,
		@sShiftFreezeInAmt AS wShiftFreezeInAmt,
		@sShiftFreezeOutAmt AS wShiftFreezeOutAmt, 
		@sShiftYellowInAmt AS wShiftYellowInAmt,
		@sShiftYellowOutAmt AS wShiftYellowOutAmt,
		@sShiftCapitalGInAmt AS wShiftCapitalGInAmt,
		@sShiftCapitalGOutAmt AS wShiftCapitalGOutAmt,
		ISNULL(@sShiftCustChipBInAmt, 0) AS wShiftCustChipBInAmt,
		ISNULL(@sShiftCustChipBOutAmt, 0) AS wShiftCustChipBOutAmt,
        cb.RowID, 
		cb.wCompNo, 
		cb.wCageCodeIn, 
		cb.wDate, 
		cb.wShift, 
		cb.wLineGrp, 
		cb.wCashAmt, 
		cb.wCashChipAmt,
		cb.wNNChipAmt, 
		cb.wNNChipForeignAmt, 
		cb.wPromissoryNoteAmt, 
		cb.wBalToBeSettledAmt, 
		cb.wUpdBy, 
		cb.wUpdDt,
		cb.wType, 
		cb.wCurrCode, 
		cb.wFxRate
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
	AND
		cb.wCurrCode = @sCurrCode
	ORDER BY
		cb.wCompNo

	IF OBJECT_ID('tempdb..#sExcludeAgentCodeIn') IS NOT NULL
		DROP TABLE #sExcludeAgentCodeIn

	IF OBJECT_ID('tempdb..#sFilAgentCodeIn') IS NOT NULL
		DROP TABLE #sFilAgentCodeIn
    
    
END






GO

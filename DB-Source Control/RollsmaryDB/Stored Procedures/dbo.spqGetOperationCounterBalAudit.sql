SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spqGetOperationCounterBalAudit]
(
	/*
		大薄+貸款 = 現金+外館碼+現金碼+泥碼+本票+掛數
	*/
	/*
		exec dbo.spqGetOperationCounterBalAudit 10, '1000000001', '2013-02-12', '2', '',''
		exec dbo.spqGetOperationCounterBalAudit 21, '2100000001', '2013-02-04', '2', '',1
		exec dbo.spqGetOperationCounterBalAudit 10, '1000000001', '2014-10-28', '3', 'ZA',1
	*/
	@pCompNo	INT,
	@pCageCodeIn varchar(14),
	@pDate		DATETIME2(6),
	@pShift		VARCHAR(1),
	@pLineGrp nvarchar(10),
    @pUpdBy		BIGINT
	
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
		@sCurrCode 						varchar(3) ='HKD' 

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
        	eCounterBalAudit(wCompNo, wCageCodeIn, wDate, wShift,wType ,wLineGrp, wUpdBy,wCurrCode,wFxRate)
        VALUES
        	(@pCompNo, @pCageCodeIn, @pDate, ISNULL(@pShift,3),'B', @pLineGrp, @pUpdBy,@sCurrCode,@sFxRate)
            
        SET @sAuditRowID = @@IDENTITY
    END
    
    --Excluded LineGrp
	SELECT 
    	@sPeriodCodeIn = wPeriodCodeIn, 
        @sYearMth = wYear + wMonth 
    FROM 
    	mSettlePeriod 
	WHERE 
    	wCompNo = @pCompNo 
    AND 
    	@pDate BETWEEN wStartDate AND wEndDate
        
	SET @sCounterExcludeLineGrp = ISNULL((SELECT wCounterExcludeLineGrp FROM mCompanyLineGrp 
					WHERE wLineGrp = @pLineGrp AND wCompNo = @pCompNo AND (wEffectYearMth <= @sYearMth AND (wExpireYearMth='' OR wExpireYearMth>= @sYearMth))),'')
    
	SET @sFxRate = isnull((Select top 1 wFxRate FROM dbo.fnGetCurrList(@sCurrCode, 'HKD', @sYearMth, '', '')), 0)


    --Excluded Agent
    --temp table method
    
	CREATE TABLE #sExcludeAgentCodeIn (
		wAgentCodeIn varchar(14)
        --primary key (wAgentCodeIn)
	)

	---------------------------------------------------------
	--Declare @sInclude smallint
	IF (@pLineGrp = '') BEGIN
		--SET @sInclude = 0;
		IF (ISNULL(@sCounterExcludeLineGrp, '') != '') BEGIN			
			INSERT INTO 
    			#sExcludeAgentCodeIn
			SELECT wAgentCodeIn 
				FROM mAgent ag
				INNER JOIN (SELECT item as wLineGrp FROM dbo.fnSplit(@sCounterExcludeLineGrp,',')) as ex on ex.wLineGrp In (ag.wLineGrp, ag.wViewGrp)
				--WHERE wLineGrp IN (SELECT item FROM dbo.fnSplit(@sCounterExcludeLineGrp,','))
				--		Or wViewGrp IN (SELECT item FROM dbo.fnSplit(@sCounterExcludeLineGrp,','))
		END
    END
    ELSE BEGIN
			--SET @sInclude = 1;
			INSERT INTO 
    			#sExcludeAgentCodeIn
			SELECT wAgentCodeIn FROM mAgent 
				WHERE ISNULL(wLineGrp,'') != @pLineGrp And ISNULL(wViewGrp,'') != @pLineGrp
    END    	
    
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
		--Left Join #sExcludeAgentCodeIn ex on ex.wAgentCodeIn = ct.wAgentCodeIn
	WHERE
		ct.wAgentCodeIn NOT IN (SELECT wAgentCOdeIn FROM #sExcludeAgentCodeIn)
   -- 	((@sInclude = 0 And ex.wAgentCodeIn is null)
			--Or (@sInclude = 1 And ex.wAgentCodeIn is not null))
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
		--Left Join #sExcludeAgentCodeIn ex on ex.wAgentCodeIn = iou.wAgentCodeIn
	WHERE
    	iou.wAgentCodeIn NOT IN (SELECT wAgentCOdeIn FROM #sExcludeAgentCodeIn)
		--((@sInclude = 0 And ex.wAgentCodeIn is null)
			--Or (@sInclude = 1 And ex.wAgentCodeIn is not null))
    AND
		wCompNo = @pCompNo
	AND
		wCageCodeIn = @pCageCodeIn
	AND
		(wDate<@pDate OR (wDate = @pDate AND (@pShift IS NULL OR wShift<=@pShift)))
	AND
		wType = 'Y'


	-- 轉碼
    SELECT
    	@sShiftRollingAmt = SUM(rtd.wRolling)
    FROM
    	eOperateTranDtl rtd
    INNER JOIN
    	eOperateTran rt ON rtd.wOperateTranRID = rt.RowID
	--Left Join 
	--	#sExcludeAgentCodeIn ex on ex.wAgentCodeIn = rt.wAgentCodeIn
	WHERE
    	rt.wAgentCodeIn NOT IN (SELECT wAgentCOdeIn FROM #sExcludeAgentCodeIn)
		--((@sInclude = 0 And ex.wAgentCodeIn is null)
			--Or (@sInclude = 1 And ex.wAgentCodeIn is not null))
    AND
    	rtd.wCompNo = @pCompNo
    AND
		(rtd.wDate = @pDate AND (@pShift IS NULL OR rtd.wShift<=@pShift))
        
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
		wCompNo
    PRINT @pShift

	IF OBJECT_ID('tempdb..#sExcludeAgentCodeIn') IS NOT NULL
		DROP TABLE #sExcludeAgentCodeIn
END




GO

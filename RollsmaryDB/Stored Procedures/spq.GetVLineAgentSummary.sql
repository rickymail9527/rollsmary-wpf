SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetVLineAgentSummary] (
	--exec spq.GetVLineAgentSummary 'VE66', '', ''
	--exec spq.GetVLineAgentSummary 'VE66','','201405'
	--exec spq.GetVLineAgentSummary 'V','VE66,AA1',201405
	--exec spq.GetVLineAgentSummary 'V','VE66',201405
	@pAgentCode AS NVARCHAR(20) = '',
	@pSubAgentCode AS NVARCHAR(4000) = '',
	@pYearMonth VARCHAR(6) = ''
) AS
BEGIN
	SET NOCOUNT ON;

	DECLARE 
    	@sYear CHAR(4),
		@sMonth CHAR(2),
		@sAgentCodeIn VARCHAR(14),
		@sEndDate AS DATETIME2,
        
        @sPersonalIOU		NUMERIC(18, 4) = 0,
        @sSubIOU			NUMERIC(18, 4) = 0,
        @sPersonalRolling	NUMERIC(18, 4) = 0,
        @sSubRolling		NUMERIC(18, 4) = 0
	
	IF ISNULL(@pYearMonth, '') = '' BEGIN 
		SELECT @pYearMonth = dbo.fnGetNowPeriodYearMonth(10)
	END
	
	SET @sYear = SUBSTRING(@pYearMonth, 1, 4);
	SET @sMonth = SUBSTRING(@pYearMonth, 5, 2);
	SELECT 
    	@sAgentCodeIn = wAgentCodeIn
	FROM 
    	dbo.mAgent
	WHERE 
    	(wAgentCode = @pAgentCode OR wAgentCode_Old = @pAgentCode)
    AND 
    	wType = 'AGENT' AND wStatus = 'A' AND wLineGrp = 'V'

	SELECT 
    	@sEndDate = msp.wEndDate
	FROM 
    	dbo.mSettlePeriod msp
	WHERE 
    	msp.wCompNo = 10 AND msp.wCageCodeIn ='1000000001'
		AND msp.wYear = @sYear AND msp.wMonth = @sMonth;

	CREATE TABLE #sAgentLevel (
    	wAgentCodeIn VARCHAR(14)
    )
    
    IF ISNULL(@pSubAgentCode, '') != '' BEGIN
    	INSERT INTO 
        	#sAgentLevel (wAgentCodeIn)
		SELECT
        	al.wAgentCodeIn
        FROM
        	dbo.mAgent a
		INNER JOIN
        	dbo.fnSplit(@pSubAgentCode, ',') AS fil ON (a.wAgentCode = fil.item OR a.wAgentCode_Old = fil.item)
        INNER JOIN
        	dbo.mAgentLevel al ON a.wAgentCodeIn = al.wAgentCodeIn
        WHERE
        	al.wLvlAgentCodeIn = @sAgentCodeIn AND al.wExpireYearMth = ''
        AND
        	a.wType = 'AGENT' AND a.wStatus = 'A' AND a.wLineGrp = 'V'

		IF NOT EXISTS(SELECT 1 FROM #sAgentLevel WHERE wAgentCodeIn = @sAgentCodeIn) 
			INSERT INTO #sAgentLevel (wAgentCodeIn) VALUES (@sAgentCodeIn)
    END
    ELSE BEGIN
    	INSERT INTO 
        	#sAgentLevel (wAgentCodeIn)
        SELECT
        	al.wAgentCodeIn
        FROM
        	dbo.mAgentLevel al
        WHERE
        	al.wLvlAgentCodeIn = @sAgentCodeIn AND al.wExpireYearMth = ''
    END

	--SELECT * FROM #sAgentLevel
	;WITH cteAllIOUTran AS (
		  SELECT wAgentCodeIn, wAmountHKD, wTotSetAmtHKD, wDate, wIOUType, wTranType, wStatus FROM dbo.eIOUTran AS eit
		  UNION ALL
		  SELECT wAgentCodeIn, wAmountHKD, wTotSetAmtHKD, wDate, wIOUType, wTranType, wStatus FROM arch.vwIOUTran AS vit
	)
	SELECT
        @sPersonalIOU = SUM(CASE WHEN iou.wAgentCodeIn = @sAgentCodeIn THEN iou.wAmountHKD - iou.wTotSetAmtHKD ELSE 0 END),
		@sSubIOU = SUM(CASE WHEN iou.wAgentCodeIn != @sAgentCodeIn THEN iou.wAmountHKD - iou.wTotSetAmtHKD ELSE 0 END)
	FROM
		cteAllIOUTran iou
    INNER JOIN
        #sAgentLevel filAgent ON iou.wAgentCodeIn = filAgent.wAgentCodeIn
    WHERE
        iou.wDate <= @sEndDate 
    AND
        iou.wIOUType != 'CH'
	AND 
		iou.wTranType LIKE '%O'
	AND 
		iou.wStatus <> 'C'

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(ISNULL(NULLIF(@pYearMonth, ''), '190001'), '01'))

	
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchRollTran VARCHAR(1);

		SET @sTable = 'eRollTran';
		SET @sDateTime = CONCAT(ISNULL(NULLIF(@pYearMonth, ''), '190001'), '01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchRollTran OUTPUT;	--varchar(1)
	
	;With cteAllRollTran AS
	(
		Select RowID, wTranNo, wShowType from arch.vwRollTran WITH (nolock) WHERE @sUseArchRollTran = 'Y'
		UNION ALL
		Select RowID, wTranNo, wShowType from dbo.eRollTran WITH (nolock)
	), cteAllRollTranDtl AS
	(
		Select RowID, wAgentCodeIn, wRolling,wTranNo, wYear, wMonth from arch.vwRollTranDtl WITH (nolock) WHERE @sUseArchRollTran = 'Y'
		UNION ALL
		Select RowID, wAgentCodeIn, wRolling,wTranNo, wYear, wMonth from dbo.eRollTranDtl WITH (nolock)
	)
	SELECT
        @sPersonalRolling = SUM(CASE WHEN rtd.wAgentCodeIn = @sAgentCodeIn THEN rtd.wRolling ELSE 0 END),
		@sSubRolling = SUM(CASE WHEN rtd.wAgentCodeIn != @sAgentCodeIn THEN rtd.wRolling ELSE 0 END)
	FROM 
        cteAllRollTranDtl rtd
    INNER JOIN
        cteAllRollTran rt ON rtd.wTranNo = rt.wTranNo
    INNER JOIN
        #sAgentLevel al ON rtd.wAgentCodeIn = al.wAgentCodeIn
    WHERE
        rtd.wYear = @sYear AND rtd.wMonth = @sMonth
	AND 
        ISNULL(rt.wShowType,'') IN ('','BX','E')
	
	SELECT 
		wAgentCodeIn = ISNULL(@sAgentCodeIn, ''),
		wTtlAmt = ISNULL(@sPersonalIOU, 0) + ISNULL(@sSubIOU, 0),
		wPersonalAmt = ISNULL(@sPersonalIOU, 0),
		wSubAmt = ISNULL(@sSubIOU, 0),
		wPersonalRoll = ISNULL(@sPersonalRolling, 0),
		wSubRoll = ISNULL(@sSubRolling, 0)

	DROP TABLE #sAgentLevel
END
GO

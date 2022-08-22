SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetVLineAgentSummary] (
	--exec spq.GetVLineAgentSummary 'VV5', '', ''
	--exec spq.GetVLineAgentSummary 'VE66','','201405'
	--exec spq.GetVLineAgentSummary 'V','VE66,AA1',201405
	--exec spq.GetVLineAgentSummary 'V','VE66',201405
	@pAgentCode AS NVARCHAR(20) = '',
	@pSubAgentCode AS NVARCHAR(4000) = '',
	@pYearMonth VARCHAR(6) = ''
) AS
BEGIN
	SET NOCOUNT ON;

	-- For DBML
	/*
	SELECT 
		wAgentCodeIn = CAST('' AS VARCHAR(14)),
		wCurrCode = CAST('' AS VARCHAR(6)),
		wPersonalAmt = CAST(0 AS NUMERIC(18, 4)),
		wSubAmt = CAST(0 AS NUMERIC(18, 4)),
		wPersonalAmtHKD = CAST(0 AS NUMERIC(18, 4)),
		wSubAmtHKD = CAST(0 AS NUMERIC(18, 4)),
		wPersonalRoll = CAST(0 AS NUMERIC(18, 4)),
		wSubRoll = CAST(0 AS NUMERIC(18, 4))
	RETURN;
	*/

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
		SELECT wAgentCodeIn, wCurrCode, wAmount, wTotSetAmt, wAmountHKD, wTotSetAmtHKD, wDate, wIOUType, wTranType, wStatus FROM dbo.eIOUTran AS eit
		WHERE
			wDate <= @sEndDate
		AND
			wIOUType <> 'CH'
		AND
			wTranType LIKE '%O'
		AND
			wStatus = 'O'
		UNION ALL
		SELECT wAgentCodeIn, wCurrCode, wAmount, wTotSetAmt, wAmountHKD, wTotSetAmtHKD, wDate, wIOUType, wTranType, wStatus FROM arch.vwIOUTran AS vit
		WHERE
			wDate <= @sEndDate
		AND
			wIOUType <> 'CH'
		AND
			wTranType LIKE '%O'
		AND
			wStatus = 'O'
	)

	SELECT
		iou.wCurrCode,
        wPersonalAmtHKD = SUM(CASE WHEN iou.wAgentCodeIn = @sAgentCodeIn THEN iou.wAmountHKD - iou.wTotSetAmtHKD ELSE 0 END),
		wSubAmtHKD = SUM(CASE WHEN iou.wAgentCodeIn != @sAgentCodeIn THEN iou.wAmountHKD - iou.wTotSetAmtHKD ELSE 0 END),
        wPersonalAmt = SUM(CASE WHEN iou.wAgentCodeIn = @sAgentCodeIn THEN iou.wAmount - iou.wTotSetAmt ELSE 0 END),
		wSubAmt = SUM(CASE WHEN iou.wAgentCodeIn != @sAgentCodeIn THEN iou.wAmount - iou.wTotSetAmt ELSE 0 END)
	INTO
		#vTblIOU
	FROM
		#sAgentLevel filAgent
    INNER JOIN
        cteAllIOUTran iou ON iou.wAgentCodeIn = filAgent.wAgentCodeIn
	GROUP BY
		iou.wCurrCode


	-- Rolling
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
		where
			ISNULL(wShowType,'') IN ('','BX','E')
	), cteAllRollTranDtl AS
	(
		Select RowID, wAgentCodeIn, wCurrCode, wRolling,wTranNo, wYear, wMonth from arch.vwRollTranDtl WITH (nolock) WHERE @sUseArchRollTran = 'Y'
		UNION ALL
		Select RowID, wAgentCodeIn, wCurrCode, wRolling,wTranNo, wYear, wMonth from dbo.eRollTranDtl WITH (nolock)
		WHERE
			wYear = @sYear AND wMonth = @sMonth
	)
	SELECT
		rtd.wCurrCode,
        wPersonalRoll = SUM(CASE WHEN rtd.wAgentCodeIn = @sAgentCodeIn THEN rtd.wRolling ELSE 0 END),
		wSubRoll = SUM(CASE WHEN rtd.wAgentCodeIn != @sAgentCodeIn THEN rtd.wRolling ELSE 0 END)
	INTO
		#vTblRolling
	FROM 
        cteAllRollTranDtl rtd
    INNER JOIN
        cteAllRollTran rt ON rtd.wTranNo = rt.wTranNo
    INNER JOIN
        #sAgentLevel al ON rtd.wAgentCodeIn = al.wAgentCodeIn
	GROUP BY
		rtd.wCurrCode
        
	
	SELECT 
		wAgentCodeIn = ISNULL(@sAgentCodeIn, ''),
		wCurrCode = ISNULL(iou.wCurrCode, r.wCurrCode),
		wPersonalAmt = ISNULL(iou.wPersonalAmt, 0),
		wSubAmt = ISNULL(iou.wSubAmt, 0),
		wPersonalAmtHKD = ISNULL(iou.wPersonalAmtHKD, 0),
		wSubAmtHKD = ISNULL(iou.wSubAmtHKD, 0),
		wPersonalRoll = ISNULL(r.wPersonalRoll, 0),
		wSubRoll = ISNULL(r.wSubRoll, 0)
	FROM
		#vTblIOU iou
	FULL JOIN
		#vTblRolling r ON iou.wCurrCode = r.wCurrCode

	DROP TABLE IF EXISTS #sAgentLevel;
	DROP TABLE IF EXISTS #vTblIOU;
	DROP TABLE IF EXISTS #vTblRolling;
END
GO

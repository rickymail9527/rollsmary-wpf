SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- Use Rollex
CREATE PROCEDURE [dbo].[spqGetVLineAgentSummary] (
	--exec spqGetVLineAgentSummary 'VE66', '', ''
	--exec spqGetVLineAgentSummary 'VE66','','201405'
	--exec spqGetVLineAgentSummary 'V','VE66,AA1',201405
	--exec spqGetVLineAgentSummary 'V','VE66',201405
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
    	mAgent
	WHERE 
    	wAgentCode = @pAgentCode OR wAgentCode_Old = @pAgentCode
    AND 
    	wType = 'AGENT' AND wStatus = 'A' AND wLineGrp = 'V'

	SELECT 
    	@sEndDate = msp.wEndDate
	FROM 
    	mSettlePeriod msp
	WHERE 
    	msp.wCompNo = 10 AND msp.wYear = @sYear AND msp.wMonth = @sMonth;

	CREATE TABLE #sAgentLevel (
    	wAgentCodeIn VARCHAR(14)
    )
    
    IF ISNULL(@pSubAgentCode, '') != '' BEGIN
    	INSERT INTO 
        	#sAgentLevel (wAgentCodeIn)
		SELECT
        	al.wAgentCodeIn
        FROM
        	mAgent a
		INNER JOIN
        	dbo.fnSplit(@pSubAgentCode, ',') AS fil ON a.wAgentCode = fil.item OR a.wAgentCode_Old = fil.item
        INNER JOIN
        	mAgentLevel al ON a.wAgentCodeIn = al.wAgentCodeIn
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
        	wAgentCodeIn
        FROM
        	mAgentLevel al
        WHERE
        	wLvlAgentCodeIn = @sAgentCodeIn AND al.wExpireYearMth = ''
    END

	--SELECT * FROM #sAgentLevel

	SELECT
        @sPersonalIOU = SUM(CASE WHEN iou.wAgentCodeIn = @sAgentCodeIn THEN iou.wAmountHKD ELSE 0 END * CASE WHEN wTranType LIKE '%O' THEN 1 ELSE -1 END),
		@sSubIOU = SUM(CASE WHEN iou.wAgentCodeIn != @sAgentCodeIn THEN iou.wAmountHKD ELSE 0 END * CASE WHEN wTranType LIKE '%O' THEN 1 ELSE -1 END)
	FROM
		eIOUTran iou
    INNER JOIN
        #sAgentLevel filAgent ON iou.wAgentCodeIn = filAgent.wAgentCodeIn
    WHERE
        wDate <= @sEndDate 
    AND
        iou.wIOUType != 'CH'

	SELECT
        @sPersonalRolling = SUM(CASE WHEN rtd.wAgentCodeIn = @sAgentCodeIn THEN rtd.wRolling ELSE 0 END),
		@sSubRolling = SUM(CASE WHEN rtd.wAgentCodeIn != @sAgentCodeIn THEN rtd.wRolling ELSE 0 END)
	FROM 
        eRollTranDtl rtd
    INNER JOIN
        eRollTran rt ON rtd.wTranNo = rt.wTranNo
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

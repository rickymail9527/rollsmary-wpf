SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[RecalAgentBalRollingMth]
(
	-- EXEC RecalAgentBalRollingMth @pAgentCodeIn = '', @pYearMth = CONCAT(YEAR(GETDATE()) + FORMAT(MONTH(GETDATE(), '00')))
	@pAgentCodeIn			VARCHAR(14) = '',
    @pYearMth				CHAR(6) = '',
    @pCompNo				INT = 0,
	@pCageCodeIn			VARCHAR(14) = '',
    @pReturnDiffRecord		CHAR(1) = 'Y',
    @pUpdate				VARCHAR = 'N'
)
AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ COMMITTED
	
--DECLARE @sUseArch VARCHAR(1)
--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(ISNULL(NULLIF(@pYearMth, ''), '190001'), '01'))
    	
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchRollTran VARCHAR(1);

		SET @sTable = 'eRollTran';
		SET @sDateTime = CONCAT(ISNULL(NULLIF(@pYearMth, ''), '190001'), '01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchRollTran OUTPUT;	--varchar(1)

   ;WITH cteAllRollTranDtl AS
	   (
		  SELECT RowID, wAgentCodeIn, wRolling, wFxRate, wFxRateChip, wSetType, wSettleInstantTranNo, wCageCodeIn, wCompNo, wTranNo, wYear, wMonth
		  FROM dbo.eRollTranDtl AS ertd WITH (NOLOCK)
		  WHERE (	@pAgentCodeIn = ''
				  OR ertd.wAgentCodeIn = @pAgentCodeIn
			   )
			   AND (   @pYearMth = ''
					 OR CONCAT(ertd.wYear, ertd.wMonth) = @pYearMth
				  )
		  UNION ALL
		  SELECT RowID, wAgentCodeIn, wRolling, wFxRate, wFxRateChip, wSetType, wSettleInstantTranNo, wCageCodeIn, wCompNo, wTranNo, wYear, wMonth
		  FROM arch.vwRollTranDtl AS vrtd WITH (NOLOCK)
		  WHERE @sUseArchRollTran = 'Y'
		   AND
				(	@pAgentCodeIn = ''
				  OR vrtd.wAgentCodeIn = @pAgentCodeIn
			   )
			   AND (   @pYearMth = ''
					 OR CONCAT(vrtd.wYear, vrtd.wMonth) = @pYearMth
				  )
	   )
	SELECT *
	INTO #tmpRollTranDtl
	FROM cteAllRollTranDtl rtd WITH (NOLOCK)
	--WHERE (
	--		@pAgentCodeIn = ''
	--		OR rtd.wAgentCodeIn = @pAgentCodeIn
	--		)
	--	AND (
	--		@pYearMth = ''
	--		OR CONCAT (rtd.wYear, rtd.wMonth) = @pYearMth
	--		)

	;WITH cteAllRollTran AS
    (
	   SELECT RowID, wTranNo, wStatus, wShowType, wCompNo, wCurrCode FROM dbo.eRollTran AS ert WITH (NOLOCK)
	   UNION ALL
	   SELECT RowID, wTranNo, wStatus, wShowType, wCompNo, wCurrCode FROM arch.vwRollTran AS vrt WITH (NOLOCK) WHERE @sUseArchRollTran = 'Y'
    )
    SELECT
    	rtd.wAgentCodeIn,
        wYearMth = CONCAT(rtd.wYear, rtd.wMonth),
        rt.wCompNo,
        rt.wCurrCode,
        --wRolling = SUM(CASE WHEN isnull(rt.wShowType,'') IN ('','BX') THEN rtd.wRolling ELSE 0 END),
        --wRollingHKD = SUM(CASE WHEN isnull(rt.wShowType,'') IN ('','BX') THEN rtd.wRolling * rtd.wFxRate ELSE 0 END),
        --wRollingKey = SUM(CASE WHEN rtd.wSetType = 'KEY' AND isnull(rt.wShowType,'') IN ('','BX') THEN rtd.wRolling ELSE 0 END),
        --wRollingKeyHKD = SUM(CASE WHEN rtd.wSetType = 'KEY' AND isnull(rt.wShowType,'') IN ('','BX') THEN rtd.wRolling * rtd.wFxRate ELSE 0 END),
        --wRollingClosed = SUM(CASE WHEN rt.wStatus = 'C' AND isnull(rt.wShowType,'') IN ('','BX') THEN rtd.wRolling ELSE 0 END),
        --wRollingClosedHKD = SUM(CASE WHEN rt.wStatus = 'C' AND isnull(rt.wShowType,'') IN ('','BX') THEN rtd.wRolling * rtd.wFxRate ELSE 0 END),
        --wRollingInstantSettled = SUM(CASE WHEN ISNULL(rtd.wSettleInstantTranNo, '') != '' AND isnull(rt.wShowType,'') IN ('','BX') THEN rtd.wRolling ELSE 0 END),
        --wRollingInstantSettledHKD = SUM(CASE WHEN ISNULL(rtd.wSettleInstantTranNo, '') != '' AND isnull(rt.wShowType,'') IN ('','BX') THEN rtd.wRolling * rtd.wFxRate ELSE 0 END),

		wRolling = SUM(rtd.wRolling),
        wRollingHKD = SUM(rtd.wRolling * rtd.wFxRate * rtd.wFxRateChip),
        wRollingKey = SUM(CASE WHEN rtd.wSetType = 'KEY'  THEN rtd.wRolling ELSE 0 END),
        wRollingKeyHKD = SUM(CASE WHEN rtd.wSetType = 'KEY'  THEN rtd.wRolling * rtd.wFxRate * rtd.wFxRateChip ELSE 0 END),
        wRollingClosed = SUM(CASE WHEN rt.wStatus = 'C'  THEN rtd.wRolling ELSE 0 END),
        wRollingClosedHKD = SUM(CASE WHEN rt.wStatus = 'C'  THEN rtd.wRolling * rtd.wFxRate * rtd.wFxRateChip ELSE 0 END),
        wRollingInstantSettled = SUM(CASE WHEN ISNULL(rtd.wSettleInstantTranNo, '') != '' THEN rtd.wRolling ELSE 0 END),
        wRollingInstantSettledHKD = SUM(CASE WHEN ISNULL(rtd.wSettleInstantTranNo, '') != '' THEN rtd.wRolling * rtd.wFxRate * rtd.wFxRateChip ELSE 0 END),
		
        wRollingBPlay = ISNULL(SUM(CASE WHEN isnull(rt.wShowType,'') IN ('B','BG','BE') THEN rtd.wRolling ELSE 0 END), 0),
        wRollingBPlayHKD = ISNULL(SUM(CASE WHEN isnull(rt.wShowType,'') IN ('B','BG','BE') THEN rtd.wRolling * rtd.wFxRate * rtd.wFxRateChip ELSE 0 END), 0),
        wRollingInstantSettledBPlay = SUM(CASE WHEN ISNULL(rtd.wSettleInstantTranNo, '') != '' AND isnull(rt.wShowType,'') IN ('B','BG','BE') THEN rtd.wRolling ELSE 0 END),
        wRollingInstantSettledBPlayHKD = SUM(CASE WHEN ISNULL(rtd.wSettleInstantTranNo, '') != '' AND isnull(rt.wShowType,'') IN ('B','BG','BE') THEN rtd.wRolling * rtd.wFxRate * rtd.wFxRateChip ELSE 0 END),
		rtd.wCageCodeIn
    INTO
    	#sAgentBalRollingMth
    FROM
    	#tmpRollTranDtl rtd 
    INNER JOIN
    	cteAllRollTran rt WITH (NOLOCK) ON rtd.wTranNo = rt.wTranNo
	WHERE (
			@pCompNo = 0
			OR rtd.wCompNo = @pCompNo
			)
		AND (
			@pCageCodeIn = ''
			OR rtd.wCageCodeIn = @pCageCodeIn
			)
    GROUP BY
    	rtd.wAgentCodeIn, CONCAT(rtd.wYear, rtd.wMonth), rt.wCompNo, rt.wCurrCode, rtd.wCageCodeIn
        
    -- Find Differences
    IF @pReturnDiffRecord = 'Y' BEGIN
   	SELECT 
    	tmp.wYearMth, tmp.wAgentCodeIn, tmp.wCompNo, tmp.wCageCodeIn, tmp.wCurrCode,
        tmp.wRolling, tmp.wRollingHKD, tmp.wRollingKey, tmp.wRollingKeyHKD, tmp.wRollingClosed, tmp.wRollingClosedHKD, 
        tmp.wRollingInstantSettled, tmp.wRollingInstantSettledHKD, tmp.wRollingBPlay, tmp.wRollingBPlayHKD, tmp.wRollingInstantSettledBPlay, tmp.wRollingInstantSettledBPlayHKD,
        wSeperater = '<NEW || OLD>',
        abrm.wRolling, abrm.wRollingHKD, abrm.wRollingKey, abrm.wRollingKeyHKD, abrm.wRollingClosed, abrm.wRollingClosedHKD,
        abrm.wRollingInstantSettled, abrm.wRollingInstantSettledHKD, abrm.wRollingBPlay, abrm.wRollingBPlayHKD, abrm.wRollingInstantSettledBPlay, abrm.wRollingInstantSettledBPlayHKD
    FROM 
		#sAgentBalRollingMth tmp
    LEFT JOIN
    	mAgentBalRollingMth abrm ON tmp.wYearMth = abrm.wYearMth AND tmp.wAgentCodeIn = abrm.wAgentCodeIn AND tmp.wCompNo = abrm.wCompNo AND tmp.wCurrCode = abrm.wCurrCode AND abrm.wCageCodeIn = tmp.wCageCodeIn
    WHERE
		abrm.wRolling != tmp.wRolling OR abrm.wRollingHKD != ROUND(tmp.wRollingHKD,4)
    OR
		abrm.wRollingKey != tmp.wRollingKey OR abrm.wRollingKeyHKD != ROUND(tmp.wRollingKeyHKD,4)
    OR
		abrm.wRollingClosed != tmp.wRollingClosed OR abrm.wRollingClosedHKD != ROUND(tmp.wRollingClosedHKD,4)
    OR
    	abrm.wRollingInstantSettled != tmp.wRollingInstantSettled OR abrm.wRollingInstantSettledHKD != ROUND(tmp.wRollingInstantSettledHKD,4)
    OR
    	abrm.wRollingBPlay != tmp.wRollingBPlay OR abrm.wRollingBPlayHKD != ROUND(tmp.wRollingBPlayHKD,4)
    OR
    	abrm.wRollingInstantSettledBPlay != tmp.wRollingInstantSettledBPlay OR abrm.wRollingInstantSettledBPlayHKD != ROUND(tmp.wRollingInstantSettledBPlayHKD,4)
    OR
    	abrm.wYearMth IS NULL
    END
    
    IF @pUpdate = 'Y' BEGIN
    	DECLARE @sNow DATETIME2 
        SET @sNow = dbo.fnUTC8Now();

    	IF (@pAgentCodeIn = '' AND @pYearMth = '' AND @pCompNo = 0 AND @pCageCodeIn = '') BEGIN
	    	TRUNCATE TABLE dbo.mAgentBalRollingMth
        END
        ELSE BEGIN
        	DELETE 
            	dbo.mAgentBalRollingMth 
            WHERE 
				(@pAgentCodeIn = '' OR wAgentCodeIn = @pAgentCodeIn)
			AND
				(@pYearMth = '' OR wYearMth = @pYearMth)
			AND
				(@pCompNo = 0 OR wCompNo = @pCompNo)
			AND
				(@pCageCodeIn = '' OR wCageCodeIn = @pCageCodeIn)
        END
        
        INSERT INTO
        	dbo.mAgentBalRollingMth 
            (wYearMth, wAgentCodeIn, wCompNo, wCurrCode, wRolling, wRollingHKD, wRollingKey, wRollingKeyHKD, 
            wRollingClosed, wRollingClosedHKD, wRollingInstantSettled, wRollingInstantSettledHKD, 
			wRollingBPlay, wRollingBPlayHKD, wRollingInstantSettledBPlay, wRollingInstantSettledBPlayHKD, wUpdDt, wCageCodeIn)
        SELECT
        	wYearMth, wAgentCodeIn, wCompNo, wCurrCode, wRolling, wRollingHKD, wRollingKey, wRollingKeyHKD, 
			wRollingClosed, wRollingClosedHKD, wRollingInstantSettled, wRollingInstantSettledHKD, 
			wRollingBPlay, wRollingBPlayHKD, wRollingInstantSettledBPlay, wRollingInstantSettledBPlayHKD, @sNow, wCageCodeIn
        FROM
        	#sAgentBalRollingMth
    END
    
	IF OBJECT_ID('tempdb..#sAgentBalRollingMth') IS NOT NULL
		DROP TABLE #sAgentBalRollingMth;
END
GO

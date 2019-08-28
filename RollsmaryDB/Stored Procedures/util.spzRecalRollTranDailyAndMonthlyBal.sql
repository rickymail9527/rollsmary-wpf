SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[spzRecalRollTranDailyAndMonthlyBal]
(
	-- exec [util].[spzRecalRollTranDailyAndMonthlyBal] '09/12/2012', 10, '1000010180', 0
	@pFRollDateTime AS			DATETIME2 = '2012-06-01',
    @pCompNo AS					INT = 0,
    @pAgentCodeIn varchar(14) = '',
    @pRun	AS					BIT = 0
)
AS
BEGIN

    CREATE TABLE #sRollTranDtl (
	    RowID  			BIGINT,
	   wDailyBal 		NUMERIC(22, 4),
	   wMthBal 		NUMERIC(22, 4),
	    wCageDailyBal	NUMERIC(18,4),
	    wCageMthBal		NUMERIC(18,4)
    )

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(@pFRollDateTime)
	
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchRollTran VARCHAR(1);

		SET @sTable = 'eRollTran';
		SET @sDateTime = @pFRollDateTime;
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchRollTran OUTPUT;	--varchar(1)

    ;WITH cteAllRollTran AS (
		  SELECT ert.wCompNo, ert.wAgentCodeIn, ert.wCurrCode, ert.wShowType, ert.wCardCode, ert.wTranNo
		  FROM dbo.eRollTran AS ert WITH (NOLOCK)
		  WHERE (	@pCompNo = 0
				  OR ert.wCompNo = @pCompNo
			   )
			   AND (   ert.wAgentCodeIn = @pAgentCodeIn
					 OR ISNULL(@pAgentCodeIn, '') = ''
				  )
		  UNION ALL 
		  SELECT vrt.wCompNo, vrt.wAgentCodeIn, vrt.wCurrCode, vrt.wShowType, vrt.wCardCode, vrt.wTranNo
		  FROM arch.vwRollTran AS vrt WITH (NOLOCK)
		   WHERE @sUseArchRollTran = 'Y'
			   AND (	@pCompNo = 0
				  OR vrt.wCompNo = @pCompNo
			   )
			   AND (   vrt.wAgentCodeIn = @pAgentCodeIn
					 OR ISNULL(@pAgentCodeIn, '') = ''
				  )
		),
		cteAllRollTranDtl AS (
		  SELECT ertd.RowID, ertd.wDate, ertd.wYear, ertd.wMonth, ertd.wRollDateTime, ertd.wTranNo FROM dbo.eRollTranDtl AS ertd WITH (NOLOCK) WHERE ertd.wRollDateTime>=@pFRollDateTime
		 		  UNION ALL
		  SELECT vrtd.RowID, vrtd.wDate, vrtd.wYear, vrtd.wMonth, vrtd.wRollDateTime, vrtd.wTranNo FROM arch.vwRollTranDtl AS vrtd WITH (NOLOCK) WHERE @sUseArchRollTran = 'Y' AND vrtd.wRollDateTime>=@pFRollDateTime
		)
	SELECT rtd.RowID,
		rt.wCompNo,
		rt.wAgentCodeIn,
		rt.wCurrCode,
		rtd.wDate,
		rtd.wYear,
		rtd.wMonth,
		rtd.wRollDateTime,
		rt.wShowType,
		rt.wCardCode
	INTO #sRollTran
	FROM 
        cteAllRollTran rt WITH (NOLOCK)
    INNER JOIN
        cteAllRollTranDtl rtd WITH (NOLOCK) ON rt.wTranNo = rtd.wTranNo
    WHERE 
        rtd.wRollDateTime>=@pFRollDateTime
	AND
		(@pCompNo=0 OR rt.wCompNo = @pCompNo)
    AND
        (rt.wAgentCodeIn = @pAgentCodeIn OR ISNULL(@pAgentCodeIn,'') = '');

    WITH cteAllRollTran AS (
		  SELECT ert.wCardCode, ert.wShowType, ert.wAgentCodeIn, ert.wCurrCode, ert.wTranNo FROM dbo.eRollTran AS ert
		  UNION ALL
		  SELECT vrt.wCardCode, vrt.wShowType, vrt.wAgentCodeIn, vrt.wCurrCode, vrt.wTranNo FROM arch.vwRollTran AS vrt WHERE @sUseArchRollTran = 'Y'
		),
		cteAllRollTranDtl AS (
		  SELECT ertd.wRolling, ertd.wDate, ertd.wCurrCode, ertd.wCompNo, ertd.wTranNo, ertd.wRollDateTime, ertd.wYear, ertd.wMonth FROM dbo.eRollTranDtl AS ertd
		  UNION ALL
		  SELECT vrtd.wRolling, vrtd.wDate, vrtd.wCurrCode, vrtd.wCompNo, vrtd.wTranNo, vrtd.wRollDateTime, vrtd.wYear, vrtd.wMonth FROM arch.vwRollTranDtl AS vrtd WHERE @sUseArchRollTran = 'Y'
		)
	INSERT INTO 
    	#sRollTranDtl
		(	RowID  			,
			wDailyBal 		,
			wMthBal 		,
			wCageDailyBal	,
			wCageMthBal		)
	SELECT rt.RowID,
			wDailyBal = ISNULL(SUM(ertd.wRolling * 
				CASE WHEN ertd.wDate = rt.wDate 
					AND ert.wCardCode = rt.wCardCode
					AND ertd.wCurrCode = rt.wCurrCode
					AND ((ISNULL(rt.wShowType,'') IN ('','BX','E') AND ISNULL(ert.wShowType,'') IN ('','BX','E')) OR (ISNULL(rt.wShowType,'') IN ('B','BG','BE') AND ISNULL(ert.wShowType,'') IN ('B','BG','BE'))) THEN 1 ELSE 0 END ) ,0)

			,wMthBal = ISNULL(SUM(ertd.wRolling * 
				CASE WHEN 
					ertd.wCurrCode = rt.wCurrCode
					--AND ert.wCardCode = rt.wCardCode
					AND ((ISNULL(rt.wShowType,'') IN ('','BX','E') AND ISNULL(ert.wShowType,'') IN ('','BX','E')) OR (ISNULL(rt.wShowType,'') IN ('B','BG','BE') AND ISNULL(ert.wShowType,'') IN ('B','BG','BE'))) THEN 1 ELSE 0 END) ,0)

			,wCageDailyBal = ISNULL(SUM(ertd.wRolling * 
				CASE WHEN ertd.wCompNo = rt.wCompNo 
					AND ertd.wDate = rt.wDate
					AND ert.wCardCode = rt.wCardCode
					AND ertd.wCurrCode = rt.wCurrCode 
					AND ((ISNULL(rt.wShowType,'') IN ('','BX','E') AND ISNULL(ert.wShowType,'') IN ('','BX','E')) OR (ISNULL(rt.wShowType,'') IN ('B','BG','BE') AND ISNULL(ert.wShowType,'') IN ('B','BG','BE'))) THEN 1 ELSE 0 END) ,0)

			,wCageMthBal  = ISNULL(SUM(ertd.wRolling * 
				CASE WHEN ertd.wCompNo = rt.wCompNo
					--AND ert.wCardCode = rt.wCardCode
					AND ertd.wCurrCode = rt.wCurrCode
					AND ((ISNULL(rt.wShowType,'') IN ('','BX','E') AND ISNULL(ert.wShowType,'') IN ('','BX','E')) OR (ISNULL(rt.wShowType,'') IN ('B','BG','BE') AND ISNULL(ert.wShowType,'') IN ('B','BG','BE'))) THEN 1 ELSE 0 END) ,0)
	FROM #sRollTran rt
	INNER JOIN cteAllRollTran ert
	ON rt.wAgentCodeIn = ert.wAgentCodeIn
	AND rt.wCurrCode = ert.wCurrCode
	INNER JOIN cteAllRollTranDtl ertd
	ON ertd.wTranNo = ert.wTranNo
	AND ertd.wRollDateTime <= rt.wRollDateTime
	AND ertd.wYear = rt.wYear
	AND ertd.wMonth = rt.wMonth
	GROUP BY rt.RowID;
	
WITH cteAllRollTranDtl AS (
    SELECT
	   ertd.RowID, ertd.wCompNo, ertd.wCageCodeIn, ertd.wTranNo, ertd.wSeqNo, ertd.wDate, ertd.wShift, ertd.wPeriodCodeIn, ertd.wRollDateTime, ertd.wCashType,
	   ertd.wRolling, ertd.wDailyBal, ertd.wMthBal, ertd.wRemark, ertd.wSetType, ertd.wUpdBy, ertd.wUpdDt, ertd.wPrtPage, ertd.wPrtRow, ertd.wRollTranBal,
	   ertdi.wIOURefNo, ertd.wSettleInstantTranNo, ertd.wYear, ertd.wMonth, ertd.wAgentCodeIn, ertd.wCageDailyBal, ertd.wCageMthBal, ertd.wCurrCode, ertd.wFxRate,
	   ertd.wIsMthInterestRoll, ertd.wIsLocalCapital, ertd.wAuthBy, ertd.wFxRateChip, ertd.wRollingHKD, ertd.wTelbSessionID, ertd.wRollSource, ertd.wGuid
    FROM dbo.eRollTranDtl AS ertd WITH (NOLOCK)
	LEFT JOIN dbo.eRollTranDtlIOU ertdi ON ertdi.wReferRID=ertd.RowID
    UNION ALL
    SELECT
	   vrtd.RowID, vrtd.wCompNo, vrtd.wCageCodeIn, vrtd.wTranNo, vrtd.wSeqNo, vrtd.wDate, vrtd.wShift, vrtd.wPeriodCodeIn, vrtd.wRollDateTime, vrtd.wCashType,
	   vrtd.wRolling, vrtd.wDailyBal, vrtd.wMthBal, vrtd.wRemark, vrtd.wSetType, vrtd.wUpdBy, vrtd.wUpdDt, vrtd.wPrtPage, vrtd.wPrtRow, vrtd.wRollTranBal,
	   ertdi.wIOURefNo, vrtd.wSettleInstantTranNo, vrtd.wYear, vrtd.wMonth, vrtd.wAgentCodeIn, vrtd.wCageDailyBal, vrtd.wCageMthBal, vrtd.wCurrCode, vrtd.wFxRate,
	   vrtd.wIsMthInterestRoll, vrtd.wIsLocalCapital, vrtd.wAuthBy, vrtd.wFxRateChip, vrtd.wRollingHKD, vrtd.wTelbSessionID, vrtd.wRollSource, vrtd.wGuid
    FROM arch.vwRollTranDtl AS vrtd WITH (NOLOCK) 
	LEFT JOIN dbo.eRollTranDtlIOU ertdi ON ertdi.wReferRID=vrtd.RowID
	WHERE @sUseArchRollTran = 'Y'
)
SELECT
    rtd.RowID ,
    rtd.wCompNo ,
    rtd.wCageCodeIn ,
    rtd.wTranNo ,
    rtd.wSeqNo ,
    rtd.wDate ,
    rtd.wShift ,
    rtd.wPeriodCodeIn ,
    rtd.wRollDateTime ,
    rtd.wCashType ,
    rtd.wRolling ,
    rtd.wDailyBal ,
    rtd.wMthBal ,
    rtd.wRemark ,
    rtd.wSetType ,
    rtd.wUpdBy ,
    rtd.wUpdDt ,
    rtd.wPrtPage ,
    rtd.wPrtRow ,
    rtd.wRollTranBal ,
    rtd.wIOURefNo ,
    rtd.wSettleInstantTranNo ,
    rtd.wYear ,
    rtd.wMonth ,
    rtd.wAgentCodeIn ,
    rtd.wCageDailyBal ,
    rtd.wCageMthBal ,
    rtd.wCurrCode ,
    rtd.wFxRate ,
    rtd.wIsMthInterestRoll ,
    rtd.wIsLocalCapital ,
    rtd.wAuthBy ,
    rtd.wFxRateChip ,
    rtd.wRollingHKD ,
    rtd.wTelbSessionID ,
    rtd.wRollSource ,
    t.RowID ,
    t.wDailyBal ,
    t.wMthBal ,
    t.wCageDailyBal ,
    t.wCageMthBal
FROM
	cteAllRollTranDtl rtd WITH (NOLOCK)
INNER JOIN
	#sRollTranDtl t ON rtd.RowID = t.RowID
WHERE
	ISNULL(rtd.wDailyBal, 0) != ISNULL(t.wDailyBal, 0)
OR
	ISNULL(rtd.wMthBal, 0) != ISNULL(t.wMthBal, 0)
OR
	ISNULL(rtd.wCageDailyBal, 0) != ISNULL(t.wCageDailyBal, 0)
OR
	ISNULL(rtd.wCageMthBal, 0) != ISNULL(t.wCageMthBal, 0)

--Update Daily Balance
IF (@pRun = 1) BEGIN
    UPDATE
        rtd
    SET
        rtd.wDailyBal = ISNULL(t.wDailyBal, 0),
        rtd.wMthBal = ISNULL(t.wMthBal, 0),
		rtd.wCageDailyBal = ISNULL(t.wCageDailyBal, 0),
		rtd.wCageMthBal = ISNULL(t.wCageMthBal, 0)
    FROM
        dbo.eRollTranDtl rtd
    INNER JOIN
    	#sRollTranDtl t ON rtd.RowID = t.RowID
    WHERE
		ISNULL(rtd.wDailyBal, 0) != ISNULL(t.wDailyBal, 0)
	OR
		ISNULL(rtd.wMthBal, 0) != ISNULL(t.wMthBal, 0)
	OR
		ISNULL(rtd.wCageDailyBal, 0) != ISNULL(t.wCageDailyBal, 0)
	OR
		ISNULL(rtd.wCageMthBal, 0) != ISNULL(t.wCageMthBal, 0)
    END

END

	IF OBJECT_ID('tempdb..#sRollTranDtl') IS NOT NULL
		DROP TABLE #sRollTranDtl
	IF OBJECT_ID('tempdb..#sRollTran') IS NOT NULL 
		DROP TABLE #sRollTran




GO

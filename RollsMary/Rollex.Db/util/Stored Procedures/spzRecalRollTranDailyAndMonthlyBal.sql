CREATE PROCEDURE [util].[spzRecalRollTranDailyAndMonthlyBal]
(
	-- exec [util].[spzRecalRollTranDailyAndMonthlyBal] '09/12/2012', 10, '1000031430', 0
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


	SELECT rtd.RowID,
		rt.wCompNo,
		rt.wAgentCodeIn,
		rt.wCurrCode,
		rtd.wDate,
		rtd.wYear,
		rtd.wMonth,
		rtd.wRollDateTime,
		rt.wShowType
	INTO #sRollTran
	FROM 
        eRollTran rt WITH (NOLOCK)
    INNER JOIN
        eRollTranDtl rtd WITH (NOLOCK) ON rt.wTranNo = rtd.wTranNo
    WHERE 
        rtd.wRollDateTime>=@pFRollDateTime
	AND
		(@pCompNo=0 OR rt.wCompNo = @pCompNo)
    AND
        (rt.wAgentCodeIn = @pAgentCodeIn OR ISNULL(@pAgentCodeIn,'') = '')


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
					AND ertd.wCurrCode = rt.wCurrCode
					AND ((ISNULL(rt.wShowType,'') IN ('','BX') AND ISNULL(ert.wShowType,'') IN ('','BX')) OR (ISNULL(rt.wShowType,'') IN ('B','BG') AND ISNULL(ert.wShowType,'') IN ('B','BG'))) THEN 1 ELSE 0 END ) ,0)

			,wMthBal = ISNULL(SUM(ertd.wRolling * 
				CASE WHEN ertd.wCurrCode = rt.wCurrCode
					AND ((ISNULL(rt.wShowType,'') IN ('','BX') AND ISNULL(ert.wShowType,'') IN ('','BX')) OR (ISNULL(rt.wShowType,'') IN ('B','BG') AND ISNULL(ert.wShowType,'') IN ('B','BG'))) THEN 1 ELSE 0 END) ,0)

			,wCageDailyBal = ISNULL(SUM(ertd.wRolling * 
				CASE WHEN ertd.wCompNo = rt.wCompNo 
					AND ertd.wDate = rt.wDate
					AND ertd.wCurrCode = rt.wCurrCode 
					AND ((ISNULL(rt.wShowType,'') IN ('','BX') AND ISNULL(ert.wShowType,'') IN ('','BX')) OR (ISNULL(rt.wShowType,'') IN ('B','BG') AND ISNULL(ert.wShowType,'') IN ('B','BG'))) THEN 1 ELSE 0 END) ,0)

			,wCageMthBal  = ISNULL(SUM(ertd.wRolling * 
				CASE WHEN ertd.wCompNo = rt.wCompNo
					AND ertd.wCurrCode = rt.wCurrCode
					AND ((ISNULL(rt.wShowType,'') IN ('','BX') AND ISNULL(ert.wShowType,'') IN ('','BX')) OR (ISNULL(rt.wShowType,'') IN ('B','BG') AND ISNULL(ert.wShowType,'') IN ('B','BG'))) THEN 1 ELSE 0 END) ,0)
	FROM #sRollTran rt
	INNER JOIN dbo.eRollTran ert
	ON rt.wAgentCodeIn = ert.wAgentCodeIn
	AND rt.wCurrCode = ert.wCurrCode
	INNER JOIN dbo.eRollTranDtl ertd
	ON ertd.wTranNo = ert.wTranNo
	AND ertd.wRollDateTime <= rt.wRollDateTime
	AND ertd.wYear = rt.wYear
	AND ertd.wMonth = rt.wMonth
	GROUP BY rt.RowID
	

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
	eRollTranDtl rtd WITH (NOLOCK)
INNER JOIN
	#sRollTranDtl t ON rtd.rowid = t.rowid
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
        wDailyBal = ISNULL(t.wDailyBal, 0),
        wMthBal = ISNULL(t.wMthBal, 0),
		wCageDailyBal = ISNULL(t.wCageDailyBal, 0),
		wCageMthBal = ISNULL(t.wCageMthBal, 0)
    FROM
        eRollTranDtl rtd WITH (NOLOCK)
    INNER JOIN
    	#sRollTranDtl t ON rtd.RowId = t.RowId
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
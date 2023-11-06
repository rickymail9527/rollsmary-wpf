SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[FinApp_GetAgentTotCommission]
(
/*
	SunSupreme App
	7.12  Get Agent total commission 戶口概況-戶口總回贈 (上月/本月)

	EXEC [apiGet].[FinApp_GetAgentTotCommission] '1000010180', 'MACAU'
*/
	@pAgentCodein		VARCHAR(14),
	@pAppType			VARCHAR(20) = ''
)
AS
BEGIN
	SET NOCOUNT ON;
	---------------------------------------------------------------------------------------------------
	DECLARE @sRtnLst AS TABLE
	  ( 
		TotalPrevMthCommHKD     NUMERIC(18, 4)  NOT NULL,--上月總回贈
		TotalCurMthCommHKD		NUMERIC(18, 4)  NOT NULL --本月總回贈
	);
	
	--FOR DBML 
	
	--Select * from @sRtnLst
	--RETURN

	DECLARE @sYearMth		VARCHAR(6)
	DECLARE @sPrevMth		VARCHAR(6)

	DECLARE @sPrevMthComm	NUMERIC(18, 4)
	DECLARE @sCurMthComm	NUMERIC(18, 4)
	
	---------------------------------------------------------------------------------------------------
	-- AppType Handle
	DECLARE @sCompList TABLE
    (
		wCompNo INT
	)

	INSERT INTO @sCompList
	(
	    wCompNo
	)
	SELECT mc.wCompNo 
	FROM Rollsmary.dbo.mCompany mc
	WHERE (@pAppType = 'MACAU' OR mc.wLocation <> 'macau' OR @pAppType = '') 
		AND (@pAppType = 'INTERNATIONAL' OR mc.wLocation = 'macau' OR @pAppType = '')

	---------------------------------------------------------------------------------------------------
	--匯率
	CREATE TABLE #tmpCurrRate
	(
		wCurrCode VARCHAR(3),
		wCName NVARCHAR(30),
		wEName VARCHAR(30),
		wFxRate DECIMAL(18,6),
		wFxRateDivide DECIMAL(18,6),
		wFxRate_Mth DECIMAL(18,6),
		wFxRateDivide_Mth DECIMAL(18,6),
		wToCurrCode VARCHAR(3),
		wCurrCodeAvailable CHAR(1)
	)	
	
	--匯率
	INSERT INTO #tmpCurrRate        
	SELECT * FROM Rollsmary.[dbo].[fnGetCurrList_All]('', 'HKD', NULL, '')
	
	-- Get YearMth
	DECLARE @sCurDate DATE
	SELECT TOP 1 @sCurDate = ecs.wDate 
	FROM RollsMary.dbo.eCompShift ecs
	WHERE ecs.wCompNo = 95
	AND ecs.wComplete = 0
	
	SELECT @sYearMth = MAX(msp.wYear + msp.wMonth)
	FROM Rollsmary.dbo.mSettlePeriod msp
	WHERE @sCurDate BETWEEN msp.wStartDateTime AND msp.wEndDateTime
		AND msp.wCompNo = 95
		
	--TempUse for Test
	--SET @sYearMth = '201912'
	SET @sPrevMth = CONCAT(YEAR(DATEADD(MONTH, -1 ,@sYearMth+'01')), FORMAT(DATEADD(MONTH, -1 ,@sYearMth+'01'), 'MM'))
	---------------------------------------------------------------------------------------------------
	--Check PrevMth MthEnd Result
	IF ( 
		SELECT COUNT(1) 
		FROM RollsMary.dbo.eSettleTran est
		WHERE est.wYearMth = @sPrevMth
			AND est.wAgentCodeIn = @pAgentCodein
		) > 0
	BEGIN
		SELECT @sPrevMthComm = ISNULL(SUM(estds.wComm * tcr.wFxRate), 0)
		FROM RollsMary.dbo.eSettleTran est
		INNER JOIN @sCompList scl
			ON scl.wCompNo = est.wCompNo
		INNER JOIN RollsMary.dbo.eSettleTranDtlSum estds
			ON estds.wAgentCodeIn = est.wAgentCodeIn
			AND estds.wSettleTranNo = est.wSettleTranNo
			AND estds.wGuid = est.wGuid
		INNER JOIN #tmpCurrRate tcr
			ON tcr.wCurrCode = estds.wCurrCode
		WHERE est.wYearMth = @sPrevMth
			AND estds.wAgentCodeIn = @pAgentCodein
			AND est.wStatus <> 'X'
			AND estds.wTranType = 'H_Comm' 
		GROUP BY est.wAgentCodeIn
	END
	ELSE
	BEGIN
		EXEC Rollsmary.spa.CalAgentCurrRollComm @sPrevMth, @pAgentCodeIn, 0 , ''

		SELECT @sPrevMthComm = ISNULL(SUM(eacdd.wCommOrg * tcr.wFxRate), 0)
		FROM RollsMary.dbo.eAgentCommDrinkDtl eacdd
		INNER JOIN @sCompList scl
			ON scl.wCompNo = eacdd.wCompNo
		INNER JOIN #tmpCurrRate tcr
			ON tcr.wCurrCode = eacdd.wCurr
		WHERE eacdd.wAgentCodeIn = @pAgentCodein
			AND eacdd.wYearMth = @sPrevMth
		GROUP BY eacdd.wAgentCodeIn
	END
	
	--Check CurMth MthEnd Result
	IF ( 
		SELECT COUNT(1) 
		FROM RollsMary.dbo.eSettleTran est
		WHERE est.wYearMth = @sYearMth
			AND est.wAgentCodeIn = @pAgentCodein
		) > 0
	BEGIN
		SELECT @sCurMthComm = ISNULL(SUM(estds.wComm * tcr.wFxRate), 0)
		FROM RollsMary.dbo.eSettleTran est
		INNER JOIN @sCompList scl
			ON scl.wCompNo = est.wCompNo
		INNER JOIN RollsMary.dbo.eSettleTranDtlSum estds
			ON estds.wAgentCodeIn = est.wAgentCodeIn
			AND estds.wSettleTranNo = est.wSettleTranNo
			AND estds.wGuid = est.wGuid
		INNER JOIN #tmpCurrRate tcr
			ON tcr.wCurrCode = estds.wCurrCode
		WHERE est.wYearMth = @sYearMth
			AND estds.wAgentCodeIn = @pAgentCodein
			AND est.wStatus <> 'X'
			AND estds.wTranType = 'H_Comm' 
		GROUP BY est.wAgentCodeIn
	END
	ELSE
	BEGIN
		EXEC Rollsmary.spa.CalAgentCurrRollComm @sYearMth, @pAgentCodeIn, 0 , ''

		SELECT @sCurMthComm = ISNULL(SUM(eacdd.wCommOrg * tcr.wFxRate), 0)
		FROM RollsMary.dbo.eAgentCommDrinkDtl eacdd
		INNER JOIN @sCompList scl
			ON scl.wCompNo = eacdd.wCompNo
		INNER JOIN #tmpCurrRate tcr
			ON tcr.wCurrCode = eacdd.wCurr
		WHERE eacdd.wAgentCodeIn = @pAgentCodein
			AND eacdd.wYearMth = @sYearMth
		GROUP BY eacdd.wAgentCodeIn
	END
	
	-------------------------------------------------------------------------------
	INSERT INTO @sRtnLst
	(
	    TotalPrevMthCommHKD,
	    TotalCurMthCommHKD
	)
	VALUES
	(   ISNULL(@sPrevMthComm, 0),
	    ISNULL(@sCurMthComm, 0)  
	    )

	SELECT srl.TotalPrevMthCommHKD,
           srl.TotalCurMthCommHKD 
	FROM @sRtnLst srl

	IF OBJECT_ID('tempdb..#tmpCurrRate') IS NOT NULL
		DROP TABLE #tmpCurrRate
END




GO

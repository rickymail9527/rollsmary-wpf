SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[FinApp_GetAgentTotCommissionDtl]
(
/*
	SunSupreme App
    7.13  Get Agent total commission detail 戶口概況-戶口總回贈明細 (上月/本月)

	EXEC [apiGet].[FinApp_GetAgentTotCommissionDtl] '1000010180', 'MACAU'
*/
	@pAgentCodeIn		VARCHAR(14),
	@pAppType			VARCHAR(20) = ''
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE @sRtnLst AS TABLE
	( 
		CurrCode			VARCHAR(3),
		AgentCodeIn			VARCHAR(14),
		AgentCode_Display	NVARCHAR(30),
		AgentCName			NVARCHAR(50),
		CurMthComm			NUMERIC(18, 4),
		PrevMthComm			NUMERIC(18, 4)
	)
	--FOR DBML 
	
	--Select * from @sRtnLst
	--RETURN
	---------------------------------------------------------------------------------------------------
	DECLARE @sTempDataLst AS TABLE
	( 
		RecType				VARCHAR(10),
		CurrCode			VARCHAR(3),
		AgentCodeIn			VARCHAR(14),
		CommAmt				NUMERIC(18, 4)
	);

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
			AND est.wAgentCodeIn = @pAgentCodeIn
		) > 0
	BEGIN
		INSERT INTO @sTempDataLst
		(
		    RecType,
		    CurrCode,
		    AgentCodeIn,
		    CommAmt
		)
		SELECT 
			'PREVMTH',
			estd.wCommSettleCurrCode, 
			estd.wDnAgentCodeIn, 
			SUM(estd.wC_CommSettle+estd.wS_CommSettle+estd.wI_CommSettle+estd.wCI_CommSettle+estd.wMI_CommSettle)
		FROM RollsMary.dbo.eSettleTran est
		INNER JOIN RollsMary.dbo.eSettleTranDtl estd
			ON estd.wAgentCodeIn = est.wAgentCodeIn
			AND estd.wSettleTranNo = est.wSettleTranNo
		INNER JOIN @sCompList scl
			ON scl.wCompNo = estd.wSettleCompNo
		WHERE est.wYearMth = @sPrevMth
			AND est.wAgentCodeIn = @pAgentCodeIn
			AND est.wStatus <> 'X'
			AND estd.wTranType = 'D'
		GROUP BY estd.wCommSettleCurrCode, estd.wDnAgentCodeIn
		HAVING SUM(estd.wC_CommSettle+estd.wS_CommSettle+estd.wI_CommSettle+estd.wCI_CommSettle+estd.wMI_CommSettle) <> 0

	END
	ELSE
	BEGIN
		EXEC Rollsmary.spa.CalAgentCurrRollComm @sPrevMth, @pAgentCodeIn, 0 , ''

		INSERT INTO @sTempDataLst
		(
		    RecType,
		    CurrCode,
		    AgentCodeIn,
		    CommAmt
		)
		SELECT 'PREVMTH',
			eacdd.wCurr, 
			eacdd.wDnAgentCodeIn, 
			SUM(eacdd.wCommOrg)
		FROM RollsMary.dbo.eAgentCommDrinkDtl eacdd
		INNER JOIN @sCompList scl
			ON scl.wCompNo = eacdd.wCompNo
		WHERE eacdd.wAgentCodeIn = @pAgentCodeIn
			AND eacdd.wYearMth = @sPrevMth
		GROUP BY eacdd.wCurr, eacdd.wDnAgentCodeIn
		HAVING SUM(eacdd.wCommOrg) <> 0
	END
	
	--Check CurMth MthEnd Result
	IF ( 
		SELECT COUNT(1) 
		FROM RollsMary.dbo.eSettleTran est
		WHERE est.wYearMth = @sYearMth
			AND est.wAgentCodeIn = @pAgentCodeIn
		) > 0
	BEGIN
		INSERT INTO @sTempDataLst
		(
		    RecType,
		    CurrCode,
		    AgentCodeIn,
		    CommAmt
		)
		SELECT 
			'CURMTH',
			estd.wCommSettleCurrCode, 
			estd.wDnAgentCodeIn, 
			SUM(estd.wC_CommSettle+estd.wS_CommSettle+estd.wI_CommSettle+estd.wCI_CommSettle+estd.wMI_CommSettle)
		FROM RollsMary.dbo.eSettleTran est
		INNER JOIN RollsMary.dbo.eSettleTranDtl estd
			ON estd.wAgentCodeIn = est.wAgentCodeIn
			AND estd.wSettleTranNo = est.wSettleTranNo
		INNER JOIN @sCompList scl
			ON scl.wCompNo = estd.wSettleCompNo
		WHERE est.wYearMth = @sYearMth
			AND est.wAgentCodeIn = @pAgentCodeIn
			AND est.wStatus <> 'X'
			AND estd.wTranType = 'D'
		GROUP BY estd.wCommSettleCurrCode, estd.wDnAgentCodeIn
		HAVING SUM(estd.wC_CommSettle+estd.wS_CommSettle+estd.wI_CommSettle+estd.wCI_CommSettle+estd.wMI_CommSettle) <> 0

	END
	ELSE
	BEGIN
		EXEC Rollsmary.spa.CalAgentCurrRollComm @sYearMth, @pAgentCodeIn, 0 , ''

		INSERT INTO @sTempDataLst
		(
		    RecType,
		    CurrCode,
		    AgentCodeIn,
		    CommAmt
		)
		SELECT 'CURMTH',
			eacdd.wCurr, 
			eacdd.wDnAgentCodeIn, 
			SUM(eacdd.wCommOrg)
		FROM RollsMary.dbo.eAgentCommDrinkDtl eacdd
		INNER JOIN @sCompList scl
			ON scl.wCompNo = eacdd.wCompNo
		WHERE eacdd.wAgentCodeIn = @pAgentCodeIn
			AND eacdd.wYearMth = @sYearMth
		GROUP BY eacdd.wCurr, eacdd.wDnAgentCodeIn
		HAVING SUM(eacdd.wCommOrg) <> 0
	END

	-------------------------------------------------------------------------------
	-- Handle MACAU Data to HKD only
	IF (@pAppType = 'MACAU')
	BEGIN
		UPDATE stdl
		SET stdl.CurrCode = 'HKD', stdl.CommAmt = stdl.CommAmt * tcr.wFxRate
		--SELECT * 
		FROM @sTempDataLst stdl
		INNER JOIN #tmpCurrRate tcr
			ON tcr.wCurrCode = stdl.CurrCode
		WHERE stdl.CurrCode <> 'HKD'
	END
	-------------------------------------------------------------------------------
	SELECT srl.CurrCode AS CurrCode,
           srl.AgentCodeIn AS AgentCodein,
		   ma.wAgentCode_Display AS AgentCode_Display,
		   ma.wCName AS AgentCName,
		   SUM(IIF(srl.RecType = 'CURMTH', ISNULL(srl.CommAmt, 0), 0)) AS CurMthComm,
		   SUM(IIF(srl.RecType = 'PREVMTH', ISNULL(srl.CommAmt, 0), 0)) AS PrevMthComm
	FROM @sTempDataLst srl
	INNER JOIN RollsMary.dbo.mAgent ma
		ON ma.wAgentCodeIn = srl.AgentCodeIn
	GROUP BY srl.CurrCode,
           srl.AgentCodeIn,
		   ma.wAgentCode_Display,
		   ma.wCName
		
	IF OBJECT_ID('tempdb..#tmpCurrRate') IS NOT NULL
		DROP TABLE #tmpCurrRate
END




GO

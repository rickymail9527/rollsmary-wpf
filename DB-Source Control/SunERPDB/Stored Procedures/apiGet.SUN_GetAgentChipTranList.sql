SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[SUN_GetAgentChipTranList]
(	
	/*
	API>SUNV2 18.1 Get Agent Chip Tran  存款結賒  ()
	2019-06-28 更改取下線方式
	2019-07-09 更改取匯率方式和rollsmary一致

	-- exec apiGet.SUN_GetAgentChipTranList '1000010180'

	*/
	@pUplvlAgentCodeIn VARCHAR(14)
)
AS
BEGIN
	SET NOCOUNT ON;

	--Get Currency Rate------------------------------------------------------
	--CREATE TABLE #sTmpCurrRate
	--(
	--	wCurrCode VARCHAR(3)
	--	,wCName NVARCHAR(30)
	--	,wEName VARCHAR(30)
	--	,wFxRate DECIMAL(18,6)
	--	,wFxRateDivide DECIMAL(18,6)
	--	,wFxRate_Mth DECIMAL(18,6)
	--	,wFxRateDivide_Mth DECIMAL(18,6)
	--	,wToCurrCode VARCHAR(3)
	--	,wCurrCodeAvailable CHAR(1)
	--)
	CREATE TABLE #sTmpCurrRate(
		wCurrCode varchar(3),
		wFxRate numeric(12,6),
		wFxRateMonth numeric(12,6),
		wFxRateDefault numeric(12,6)
	) 

	CREATE TABLE #sTmpAgentBal(
		AgentCodeIn VARCHAR(14),
		AgentCode NVARCHAR(20),
		AgentCName NVARCHAR(50),
		CurrCode VARCHAR(3),
		Amount NUMERIC(18,6),
		JsonType VARCHAR(10)
	)
	CREATE INDEX Index_AgentCodeIn ON #sTmpAgentBal(AgentCodeIn)
	DECLARE @sNow DATETIME2 = dbo.fnUTC8Now();
	DECLARE @sCageYear VARCHAR(4) = DATEPART(YEAR ,@sNow),
		    @sCageMonth VARCHAR(2) =RIGHT('0'+CONVERT(VARCHAR,DATEPART(MONTH ,@sNow)),2)
		SELECT  @sCageYear =  msp.wYear, @sCageMonth= msp.wMonth
		FROM RollsMary.dbo.mSettlePeriod msp WITH(NOLOCK)
		WHERE msp.wCompNo = 95 AND @sNow BETWEEN msp.wStartDateTime AND msp.wEndDateTime;


	--INSERT INTO #sTmpCurrRate        
	--SELECT * FROM [Rollsmary].[dbo].[fnGetCurrList_All]('', 'HKD', '', '')

	INSERT INTO #sTmpCurrRate 
	SELECT mc.wCurrCode,
		(SELECT TOP 1 mcp.wFxRate FROM rollsmary.dbo.mCurrencyPeriod mcp
		WHERE mc.wCurrCode = mcp.wCurrCode 
		AND mcp.wDate <= @sNow 
		AND mcp.wToCurrCode = 'HKD'
		AND mcp.wType = 'DATE'
		ORDER BY mcp.wDate DESC), 
		(SELECT TOP 1 mcp.wFxRate FROM rollsmary.dbo.mCurrencyPeriod mcp
		WHERE mc.wCurrCode = mcp.wCurrCode 
		AND mcp.wYearMth <= (@sCageYear+ @sCageMonth)
		AND mcp.wToCurrCode = 'HKD'
		AND mcp.wType = 'MONTH'
		ORDER BY mcp.wYearMth DESC), 
		isnull( (SELECT TOP 1 mcp.wFxRate FROM rollsmary.dbo.mCurrencyPeriod mcp
		WHERE mc.wCurrCode = mcp.wCurrCode 
		AND mcp.wType = 'DEFAULT'
		ORDER BY mcp.wYearMth DESC),1) 	
	FROM rollsmary.dbo.mCurrency mc

	INSERT INTO #sTmpAgentBal
	(
	    AgentCodeIn,
	    AgentCode,
	    AgentCName,
	    CurrCode,
	    Amount,
	    JsonType
	)
    SELECT ma.wAgentCodeIn AS AgentCodeIn,
	       ma.wAgentCode AS AgentCode ,
		   ma.wCName AS AgentCName,
	       ab.wCurrCode AS CurrCode, 
		   SUM(wStoreCashChip) AS Amount,
		   JsonType = 'SUBLIST'	
	FROM [RollsMary].dbo.mAgentBal ab WITH (NOLOCK)
	INNER JOIN [RollsMary].dbo.mAgent ma WITH (NOLOCK) ON ma.wAgentCodeIn=ab.wAgentCodeIn
	WHERE ma.wUpLvlAgentCodeIn = @pUplvlAgentCodeIn AND ma.wType = 'AGENT' 
      AND (ma.wStatus = 'A' OR ma.wStatus = 'I') AND ma.wIsShareGrp = ''
	GROUP BY 
		ma.wAgentCodeIn,
		ma.wAgentCode,
		ma.wCName,
	    ab.wCurrCode

	INSERT INTO #sTmpAgentBal
	(
	    AgentCodeIn,
	    AgentCode,
	    AgentCName,
	    CurrCode,
	    Amount,
	    JsonType
	)
	SELECT stab.AgentCodeIn,
		   stab.AgentCode,
		   stab.AgentCName,
		   'HKD' AS CurrCode,
		   SUM(Amount * ISNULL(stcr.wFxRate,stcr.wFxRateDefault)) AS Amount,
		   'DATA' AS JsonType
	FROM #sTmpAgentBal stab
	LEFT JOIN #sTmpCurrRate stcr ON stcr.wCurrCode = stab.CurrCode 
	GROUP BY stab.AgentCodeIn,
			 stab.AgentCode,
			 stab.AgentCName

	SELECT  stab.AgentCodeIn,
			stab.AgentCode,
			stab.AgentCName,
			stab.CurrCode,
			stab.Amount,
			stab.JsonType
	FROM #sTmpAgentBal stab
	ORDER BY JsonType,
			 AgentCodeIn


	IF OBJECT_ID('tempdb..#sTmpAgentBal') IS NOT NULL
		DROP TABLE  #sTmpAgentBal;
	IF OBJECT_ID('tempdb..#sTmpCurrRate') IS NOT NULL
		DROP TABLE #sTmpCurrRate
END

GO

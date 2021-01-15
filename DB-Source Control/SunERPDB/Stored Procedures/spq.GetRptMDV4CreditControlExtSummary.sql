SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptMDV4CreditControlExtSummary]
/*
	Description:
	************

	Remarks: 
	********
	
	Example Execution:
	******************
	EXEC [spq].[GetRptMDV4CreditControlExtSummary] '1000010180'

	*/
     @pAgentCodeIn VARCHAR(14)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sAgentCodeIn VARCHAR(14) = @pAgentCodeIn,
	        @sAgentLatestAmt_SPECCOMM DECIMAL(18,4),
		    @slvAgentLatestAmt_SPECCOMM DECIMAL(18,4),
			@sAgentLatestAmt_PENALTY DECIMAL(18,4),
		    @slvAgentLatestAmt_PENALTY DECIMAL(18,4)
	        ;

	DECLARE @lvAgentLst TABLE (
			AgentCodeIn VARCHAR(14)		
		)
    INSERT INTO @lvAgentLst
	    (
		AgentCodeIn
		)
	SELECT DISTINCT cce.AgentCodeIn FROM dbo.CreditControlExt  cce 
    INNER JOIN RollsMary.dbo.mAgentLevel mal ON mal.wAgentCodeIn =cce.AgentCodeIn
	WHERE mal.wLvlAgentCodeIn=@sAgentCodeIn
	AND mal.wExpireYearMth = ''  AND cce.AgentCodeIn !=mal.wLvlAgentCodeIn	
	
		CREATE TABLE #tmpCurrRate
	(
		wCurrCode VARCHAR(3)
		,wCName NVARCHAR(30)
		,wEName VARCHAR(30)
		,wFxRate DECIMAL(18,6)
		,wFxRateDivide DECIMAL(18,6)
		,wFxRate_Mth DECIMAL(18,6)
		,wFxRateDivide_Mth DECIMAL(18,6)
		,wToCurrCode VARCHAR(3)
		,wCurrCodeAvailable CHAR(1)
	)

	INSERT INTO #tmpCurrRate        
	SELECT * FROM RollsMary.dbo.fnGetCurrList_All('', 'HKD', '', '')		   

				
	SET @sAgentLatestAmt_SPECCOMM= (SELECT TOP 1 ISNULL(cce.Amount* cr.wFxRate,0)
	                               FROM dbo.CreditControlExt cce
								   left JOIN #tmpCurrRate AS cr ON cr.wCurrCode = cce.CurrCode
								   WHERE  cce.RecType ='SPECCOMM'
				                   AND cce.RecStatus = 'A' AND cce.AgentCodeIn = @sAgentCodeIn ORDER BY cce.InputDate DESC)

    SET @slvAgentLatestAmt_SPECCOMM= (SELECT TOP 1 ISNULL(cce.Amount* cr.wFxRate,0) 
	                                FROM dbo.CreditControlExt cce
			                      	INNER JOIN @lvAgentLst a ON cce.AgentCodeIn = a.AgentCodeIn
									left JOIN #tmpCurrRate AS cr ON cr.wCurrCode = cce.CurrCode
				                    WHERE  cce.RecType ='SPECCOMM' AND cce.RecStatus = 'A' ORDER BY cce.InputDate DESC)

	SET @sAgentLatestAmt_PENALTY= (SELECT TOP 1 ISNULL(cce.Amount* cr.wFxRate,0)
	                              FROM dbo.CreditControlExt cce
	                              left JOIN #tmpCurrRate AS cr ON cr.wCurrCode = cce.CurrCode
	                              WHERE  cce.RecType ='PENALTY'
				                  AND cce.RecStatus = 'A' AND cce.AgentCodeIn = @sAgentCodeIn ORDER BY cce.InputDate DESC)

	SET @slvAgentLatestAmt_PENALTY= (SELECT TOP 1 ISNULL(cce.Amount* cr.wFxRate,0)
	                                FROM dbo.CreditControlExt cce
				                    INNER JOIN @lvAgentLst a ON cce.AgentCodeIn = a.AgentCodeIn
									left JOIN #tmpCurrRate AS cr ON cr.wCurrCode = cce.CurrCode
				                    WHERE  cce.RecType ='PENALTY'
				                    AND cce.RecStatus = 'A' ORDER BY cce.InputDate DESC)


   ;WITH cteAgent AS (
		SELECT COUNT(*) AS Cnt,MAX(cce.InputDate) AS InputDate,ISNULL(SUM(cce.Amount* cr.wFxRate),0) AS TotalAmt,'N' AS lvAgent, cce.RecType
	    FROM dbo.CreditControlExt cce
		left JOIN #tmpCurrRate AS cr ON cr.wCurrCode = cce.CurrCode
		 WHERE cce.RecType IN ('SPECCOMM','PENALTY')
	    AND cce.RecStatus = 'A' AND cce.AgentCodeIn = @sAgentCodeIn
	    GROUP BY cce.AgentCodeIn,cce.RecType
	  ),ctelvAgent AS (
		SELECT COUNT(*) AS Cnt ,MAX(cce.InputDate) AS InputDate,ISNULL(SUM(cce.Amount* ISNULL(cr.wFxRate,1)),0) AS TotalAmt,'Y' AS lvAgent,cce.RecType
		FROM dbo.CreditControlExt cce
	    INNER JOIN @lvAgentLst a ON cce.AgentCodeIn = a.AgentCodeIn
		left JOIN #tmpCurrRate AS cr ON cr.wCurrCode = cce.CurrCode
	    WHERE  cce.RecType IN ('SPECCOMM','PENALTY')
		AND cce.RecStatus = 'A'
		GROUP BY cce.RecType
	  )
		SELECT * ,(CASE WHEN ca.RecType = 'SPECCOMM' THEN @sAgentLatestAmt_SPECCOMM ELSE @sAgentLatestAmt_PENALTY END) AS LatestAmt  FROM cteAgent ca
		UNION ALL
        SELECT *, (CASE WHEN cla.RecType = 'SPECCOMM' THEN @slvAgentLatestAmt_SPECCOMM ELSE @slvAgentLatestAmt_PENALTY END) AS LatestAmt FROM ctelvAgent cla


	 IF OBJECT_ID('tempdb..#tmpCurrRate') IS NOT NULL
			DROP TABLE #tmpCurrRate


END
GO

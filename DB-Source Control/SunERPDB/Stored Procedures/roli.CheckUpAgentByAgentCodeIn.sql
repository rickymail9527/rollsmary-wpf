SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [roli].[CheckUpAgentByAgentCodeIn]

/*
	Description:
	************
	查核 該 上線代理 可否開下線

	#OP 38897
	公司線要檢查只可開設一層下線,  股東線要檢查只可開設兩層下線


	Remarks: 
	********
	
	Example Execution:
	******************
	-- V line 2100033984 
	-- Z line lvl 6 7000030093
	-- A line lvl 3 1000010284
	-- Q line lvl 4 2100031145
	-- A line lvl 5 9500020252 (二線股東)
	-- A line lvl 5 9500020011

	EXEC SUNERP.roli.CheckUpAgentByAgentCodeIn 
									@pAgentCodeIn = '2100031145',
									@pErrCode = '',
									@pErrMsg = ''

	*/
	@pAgentCodeIn		VARCHAR(14),
	@pErrCode			INT = 0 OUTPUT,
    @pErrMsg			NVARCHAR(200) OUTPUT
AS BEGIN
	SET NOCOUNT ON;

	
	DECLARE 
	@sAgentCodeIn   VARCHAR(14) = @pAgentCodeIn	,
	@sAgentLevel	INT

	CREATE TABLE #sOtherLineGrp (
		LineGrp		 NVARCHAR(10)
	)

	CREATE TABLE #sAgentLevel (
		AgentCodeIn		VARCHAR(14),
		AgentLevel		INT,
		LineGrp			NVARCHAR(10),
		-- IsShareGrp		CHAR(1),
		ShareLevel	INT,
		IsCapital		CHAR(1)
	)


	-- get @sAgentLevel
	SELECT 
	@sAgentLevel = ma.wAgentLevel
	FROM RollsMary.dbo.mAgent AS ma
	WHERE
    ma.wAgentCodeIn = @sAgentCodeIn

	-- 拎外線 
	INSERT INTO #sOtherLIneGrp (
		LineGrp	
	)
	SELECT DISTINCT 
	wLineGrp 
	FROM RollsMary.dbo.mCompanyLineGrp AS mclg 
	WHERE 
	mclg.wExpireYearMth = ''  
	AND mclg.wLineGrp <> ''
	AND mclg.wHaveCounter > 0


	;WITH cteAgentLvl AS ( 
	SELECT
		a.wAgentCodeIn, a.wAgentLevel, a.wLineGrp, al.wShareLevel 
	FROM
		RollsMary.dbo.mAgentLevel al
	INNER JOIN
		RollsMary.dbo.mAgent a ON al.wLvlAgentCodeIn = a.wAgentCodeIn

	WHERE
		 al.wAgentCodeIn = @sAgentCodeIn 
	 AND
		al.wExpireYearMth = ''
	)
	,cteCapitalAgents AS (
		SELECT 
		cal.wAgentCodeIn,
		(CASE WHEN SUM(ect.wCapitalAmt + ect.wForeignCapitalAmt) > 0 THEN 'Y' ELSE 'N' END) AS IsCapital
		FROM cteAgentLvl cal
		INNER JOIN 
		RollsMary.dbo.eCreditTran ect ON cal.wAgentCodeIn = ect.wAgentCodeIn
		WHERE ect.wStatus = 'O'
		GROUP BY cal.wAgentCodeIn
	)

	INSERT INTO #sAgentLevel
	(
	    AgentCodeIn,
	    AgentLevel,
	    LineGrp,
	    ShareLevel,
	    IsCapital
	)
	SELECT 
	cal.wAgentCodeIn, 
	cal.wAgentLevel, 
	cal.wLineGrp, 
	cal.wShareLevel, 
	ISNULL(cca.IsCapital, 'N') AS IsCapital
	FROM cteAgentLvl cal
	 LEFT JOIN cteCapitalAgents cca
		ON cca.wAgentCodeIn = cal.wAgentCodeIn

	--SELECT * FROM #sOtherLineGrp AS solg
	--SELECT * FROM #sAgentLevel AS sal ORDER BY sal.AgentLevel

	-- 唔係外線先CHECK
	IF (SELECT COUNT(1) 
		FROM #sAgentLevel AS sal 
		INNER JOIN #sOtherLineGrp AS solg 
			ON solg.LineGrp = sal.LineGrp ) = 0 
	BEGIN
		IF 
		
		(SELECT COUNT (1) 
		FROM #sAgentLevel AS sal WHERE sal.IsCapital = 'Y') = 0 AND @sAgentLevel > 3
		BEGIN
			SET @pErrCode = 1;
			SET @pErrMsg = N'公司線只可開設一層下線, 你所輸入的上線代理不能開戶';
			RAISERROR (@pErrMsg, 16, 1);
		END


		IF 
		@sAgentLevel > 3 AND 
		(SELECT COUNT(1)
			FROM #sAgentLevel AS sal WHERE sal.IsCapital = 'Y') > 0  AND
		(SELECT COUNT(1)
			FROM #sAgentLevel AS sal WHERE sal.AgentLevel IN (@sAgentLevel, @sAgentLevel - 1) AND sal.IsCapital = 'Y' AND sal.ShareLevel IN(1,2) ) = 0
		BEGIN
			SET @pErrCode = 2;
			SET @pErrMsg = N'股東線只可開設兩層下線, 你所輸入的上線代理不能開戶';
			RAISERROR (@pErrMsg, 16, 1);
		END


	END

	
	SELECT 
	AgentCodeIn,
    AgentLevel,
    LineGrp,
    ShareLevel,
    IsCapital 
	FROM #sAgentLevel

	IF OBJECT_ID('tempdb..#sOtherLineGrp') IS NOT NULL 
	DROP TABLE #sOtherLineGrp


	IF OBJECT_ID('tempdb..#sAgentLevel') IS NOT NULL 
	DROP TABLE #sAgentLevel
	
			

END
GO

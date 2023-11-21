SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetCashCustLabelList] (
	/*
	Description:
	************
	OP#44543 場面系統新增現金客標籤 SP
	


	Remarks: 
	********
	schema spq


	Example Execution:
	******************
	
	EXEC [spq].[GetCashCustLabelList] '[{"AgentCodeIn":"1000010601"},{"AgentCodeIn":"1000023240"}]'



	*/
	@pJson				NVARCHAR(MAX)
)
AS
BEGIN
	SET NOCOUNT ON;
	

	/*
	DECLARE @sResult TABLE (
	AgentCodeIn  VARCHAR(14),
	LabelCode	 varchar(30),
	LabelTitle   nvarchar(100),
	BackgroundColor	VARCHAR(10),
	FontColor		VARCHAR(10),
	DeptCode	 varchar(30),
	LineGrp		 nvarchar(10),
	LabelType	 varchar(50),
	Lang		 varchar(5)
	)	

	SELECT * from @sResult
	RETURN;
	--*/


	
	DECLARE	
	@sJson				NVARCHAR(MAX) = @pJson


	CREATE TABLE #sAgentCodeInList (
        AgentCodeIn				VARCHAR(14)
    );

	CREATE TABLE #sTmpUpAgentList (
		wUpAgentCodeIn		VARCHAR(14),
		wMainAgentCodeIn	VARCHAR(14),
		wIsDirectCreditAcc	CHAR(1)
		
	)

	CREATE TABLE #sCapital (
		wAgentCodeIn		VARCHAR(14),
		wCapitalAmt			NUMERIC(22,4)
	)

	CREATE TABLE #sCredit (
		wAgentCodeIn		VARCHAR(14),
		wCreditAmt			NUMERIC(22,4)
	)

	-- 計埋自己
	CREATE TABLE #sUpAgents (
		wUpAgentCodeIn		VARCHAR(14)
	)

	INSERT INTO #sAgentCodeInList
	(
	    AgentCodeIn	
	)
	SELECT
		a.AgentCodeIn
	FROM OPENJSON(@pJson) 
	WITH (			 	  
		AgentCodeIn NVARCHAR(14) '$.AgentCodeIn'		
	) AS a 
	INNER JOIN RollsMary.dbo.mAgent ma
		ON a.AgentCodeIn = ma.wAgentCodeIn
	WHERE 
		ma.wType = 'AGENT';

	INSERT INTO #sTmpUpAgentList
	(
		wUpAgentCodeIn,
		wMainAgentCodeIn,
		wIsDirectCreditAcc
	)
	SELECT
	ma.wAgentCodeIn AS wUpAgentCodeIn,
	mal.wAgentCodeIn AS MainAgentCodeIn,
	ISNULL(ma.wIsDirectCreditAcc, 'N') AS wIsDirectCreditAcc
	FROM RollsMary.dbo.mAgentLevel mal 
	INNER JOIN RollsMary.dbo.mAgent ma
		ON mal.wLvlAgentCodeIn = ma.wAgentCodeIn
	INNER JOIN #sAgentCodeInList AS sacil
		ON mal.wAgentCodeIn = sacil.AgentCodeIn
	WHERE 	
	mal.wExpireYearMth = ''


	-- PRINT
	-- SELECT * FROM #sTmpUpAgentList WHERE wMainAgentCodeIn = '1000010035'

	INSERT INTO #sUpAgents
	(
	    wUpAgentCodeIn
	)
	SELECT DISTINCT
	wUpAgentCodeIn
	FROM #sTmpUpAgentList sal

	-- PRINT
	-- SELECT * FROM #sUpAgents AS sua

	INSERT INTO #sCapital
	(
	    wAgentCodeIn,
	    wCapitalAmt
	)
	SELECT 
	sua.wUpAgentCodeIn AS wAgentCodeIn,
	SUM(ISNULL(mab.wCapitalAmt,0)) AS wCapitalAmt 
	FROM #sUpAgents sua
	LEFT JOIN RollsMary.dbo.mAgentBal mab
		ON sua.wUpAgentCodeIn = mab.wAgentCodeIn
		AND mab.wCapitalAmt > 0	
	GROUP BY sua.wUpAgentCodeIn

	
	INSERT INTO #sCredit
	(
	    wAgentCodeIn,
	    wCreditAmt
	)
	SELECT
	sua.wUpAgentCodeIn AS wAgentCodeIn,
	SUM(ISNULL(ect.wCreditAmt,0) + ISNULL(ect.wCreditCapitalAmt,0)) AS wCreditAmt
	FROM #sUpAgents sua
	LEFT JOIN RollsMary.dbo.eCreditTran ect
		ON sua.wUpAgentCodeIn = ect.wAgentCodeIn
		AND ect.wStatus = 'O'
	GROUP BY sua.wUpAgentCodeIn

	


	;WITH cteCashCust AS (
		SELECT
		sacil.AgentCodeIn
		FROM #sAgentCodeInList AS sacil
		
		EXCEPT
		SELECT DISTINCT
		sal.wMainAgentCodeIn AS AgentCodeIn
		FROM #sTmpUpAgentList sal
		INNER JOIN #sCapital AS sc
			ON sal.wUpAgentCodeIn = sc.wAgentCodeIn
		INNER JOIN #sCredit AS sc2
			ON sal.wUpAgentCodeIn = sc2.wAgentCodeIn
		WHERE
		sal.wIsDirectCreditAcc = 'Y'
		OR sc.wCapitalAmt > 0
		OR sc2.wCreditAmt > 0
	)
	SELECT
    ccc.AgentCodeIn,
	'CASHCUST' AS LabelCode,
	N'現金客' AS LabelTitle,
	'#BF5340' AS BackgroundColor,
	'#FFFFFF' AS FontColor,
	'' AS DeptCode,
	'' AS LineGrp,
	'PIT' AS LabelType,
	'zh-TW' AS Lang
	FROM cteCashCust ccc
	


	IF OBJECT_ID('tempdb..#sAgentCodeInList') IS NOT NULL 
	DROP TABLE #sAgentCodeInList	
	IF OBJECT_ID('tempdb..#sTmpUpAgentList') IS NOT NULL 
	DROP TABLE #sTmpUpAgentList	
	IF OBJECT_ID('tempdb..#sCapital') IS NOT NULL 
	DROP TABLE #sCapital	
	IF OBJECT_ID('tempdb..#sCredit') IS NOT NULL 
	DROP TABLE #sCredit	
	IF OBJECT_ID('tempdb..#sUpAgents') IS NOT NULL 
	DROP TABLE #sUpAgents	
	
END
GO

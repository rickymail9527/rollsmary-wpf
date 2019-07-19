SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[SUNCRM_GetAgentTreeView]
(
	/*
		SUN CRM 1.13 GetAgentTreeView

		exec [apiGet].[SUNCRM_GetAgentTreeView] '1000010180'
	*/

	@pAgentCodeIn AS		VARCHAR(14)
)
AS
BEGIN
    
		--DECLARE @Result TABLE (
		--	wAgentLevel int,
		--	wAgentCodeIn VARCHAR(14),
		--	wAgentCode_Display NVARCHAR(30),
		--	wCName NVARCHAR(30),
		--	wAgentType VARCHAR(30),
		--	wSubAgentCnt_Agent int,
		--	wSubAgentCnt_Player int, 
		--	wUpAgentCodeIn VARCHAR(14),
		--	wUpAgentCode_Display NVARCHAR(30),
		--	wUpCName NVARCHAR(30)
		--)
	
		--SELECT * FROM @Result
		--return
	

	CREATE TABLE #sAgentLst
        (
            wlvlAgentCodeIn VARCHAR(14) ,
            wAgentCodeIn VARCHAR(14),
			wlvlAgentLevel int
    );	
		
	CREATE INDEX #sAgentLst_idx ON #sAgentLst (wlvlAgentCodeIn ASC,wAgentCodeIn ASC)

	;WITH cteDirectLevel AS (
		SELECT mal.wAgentCodeIn, MAX(mal2.wAgentLevel) AS wDirectLevel
		FROM dbo.mAgentLevel mal 
		INNER JOIN dbo.mAgentLevel mal2
		ON mal.wAgentCodeIn = mal2.wAgentCodeIn
		AND ISNULL(mal2.wExpireYearMth,'') = ''
		INNER JOIN dbo.mAgent ma2 
		ON mal2.wLvlAgentCodeIn = ma2.wAgentCodeIn 		
		AND (ISNULL(ma2.wIsDirectCreditAcc,'N') = 'Y' OR ma2.wAgentLevel = 1)
		WHERE mal.wLvlAgentCodeIn = @pAgentCodeIn
		GROUP BY mal.wAgentCodeIn			
	)
		
	INSERT INTO #sAgentLst												
	SELECT mal.wLvlAgentCodeIn,dl.wAgentCodeIn,mal.wAgentLevel
	FROM cteDirectLevel dl
	INNER JOIN mAgentLevel mal
	ON dl.wAgentCodeIn = mal.wAgentCodeIn
	AND dl.wDirectLevel = mal.wAgentLevel
	AND ISNULL(mal.wExpireYearMth,'') = ''

	;WITH cteSubAgentCount AS (
		SELECT al.wAgentCodeIn
		,SUM(CASE WHEN (ma.wAgentType = 'AGENT') THEN 1 ELSE 0 END) AS wSubAgentCnt_Agent
		,SUM(CASE WHEN (ma.wAgentType = 'GAMBLERS') THEN 1 ELSE 0 END) AS wSubAgentCnt_Player
		FROM #sAgentLst al
		INNER JOIN dbo.mAgentLevel agl
		ON al.wAgentCodeIn = agl.wlvlAgentCodeIn
		AND al.wAgentCodeIn != agl.wAgentCodeIn
		AND agl.wExpireYearMth = ''
		INNER JOIN dbo.mAgent ma
		ON agl.wAgentCodeIn = ma.wAgentCodeIn
		GROUP BY al.wAgentCodeIn
	)

	SELECT ma.wAgentLevel,
	ma.wAgentCodeIn,
	ma.wAgentCode_Display,
	ma.wCName,
	ma.wAgentType,
	ISNULL(cnt.wSubAgentCnt_Agent,0) AS wSubAgentCnt_Agent,
	ISNULL(cnt.wSubAgentCnt_Player,0) AS wSubAgentCnt_Player,
	maup.wAgentCodeIn AS wUpAgentCodeIn,
	maup.wAgentCode_Display AS wUpAgentCode_Display,
	maup.wCName AS wUpCName
	FROM #sAgentLst al
	INNER JOIN dbo.mAgent ma
	ON al.wAgentCodeIn = ma.wAgentCodeIn
	INNER JOIN dbo.mAgent maup
	ON ma.wUpLvlAgentCodeIn = maup.wAgentCodeIn
	LEFT JOIN cteSubAgentCount cnt
	ON al.wAgentCodeIn = cnt.wAgentCodeIn

	IF object_id('tempdb..#sAgentLst') IS NOT NULL
		Drop TABLE #sAgentLst

END
GO

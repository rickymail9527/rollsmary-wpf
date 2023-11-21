SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[RS_APP_GetSubAgentInfo]
(	

	@pAgentCodeIn	VARCHAR(14)

	-- EXEC [apiGet].[RS_APP_GetSubAgentInfo] N'1000010180'
	-- EXEC [test].[RS_APP_GetSubAgentInfo] N'1000010180'						
)
AS
BEGIN
	DECLARE
		@sAgentCodeIn VARCHAR(14) = @pAgentCodeIn,
		@sYearMth VARCHAR(6) = CONVERT(VARCHAR(6), GETDATE(), 112),
		@sAgentLevel INT -- input Agent 層數

	SET NOCOUNT ON;
	--------------------------------------------------------------------------------------
	/*取出所有下線包含自己*/
	CREATE TABLE #sTmpAgentlevelInfo
	(
		[wAgentCode_Display] NVARCHAR(30),
		[wLvlAgentCodeIn] VARCHAR(14),
		[wUpLvlAgentCodeIn] VARCHAR(14),
		[wAgentCodeIn] VARCHAR(14),
		[wCName] NVARCHAR(50),
		[wAgentLevel] INT,		
		[wIsShareGrp] CHAR(1)
	);

	INSERT INTO #sTmpAgentlevelInfo(
		wAgentCode_Display,
		wLvlAgentCodeIn,
		-- wUpLvlAgentCodeIn,
		wAgentCodeIn,		
		wCName,
		wAgentLevel,		
		wIsShareGrp		
	) SELECT 
			ma.wAgentCode_Display,
			al.wLvlAgentCodeIn,
			-- ma.wUpLvlAgentCodeIn,
			al.wAgentCodeIn, 
			ma.wCName,
			ma.wAgentLevel,			
			ma.wIsShareGrp
		FROM RollsMary.dbo.fnGetLevelListWithFilter(NULL, @sYearMth, 'N', 'N', '', @sAgentCodeIn, 0, 'N') al
		JOIN RollsMary.dbo.mAgent ma ON ma.wAgentCodeIn = al.wAgentCodeIn
		WHERE ma.wType = 'AGENT' AND ma.wStatus = 'A'
	----------------------------------------------------------------------------------------------------------
	/*
		取得input Agent 層數，因為要取下一層，所以+1
	*/
	SELECT 
		@sAgentLevel = (wAgentLevel + 1)
	FROM #sTmpAgentlevelInfo
	WHERE wAgentCodeIn = @sAgentCodeIn
	
	--------------------------------------------------------------------------------------------------------
	;WITH cteFirstLevel AS (	
		SELECT wAgentCode_Display  AS 'wAgentCodeDisplay', 	wCName, wAgentLevel,wAgentCodeIn	
		FROM #sTmpAgentlevelInfo tmpali
		WHERE tmpali.wLvlAgentCodeIn = @sAgentCodeIn AND
				tmpali.wAgentLevel = @sAgentLevel
	), cteOtherLevel AS (
		SELECT wAgentCode_Display  AS 'wAgentCodeDisplay', 	wCName, wAgentLevel,wAgentCodeIn 		
		FROM #sTmpAgentlevelInfo tmpali
		WHERE tmpali.wLvlAgentCodeIn = @sAgentCodeIn AND
			tmpali.wIsShareGrp != 'Y' AND -- IsShareGrp = Y　代表股東，所以這一層開始要把
			tmpali.wAgentLevel > @sAgentLevel
	)	
	
	-------------------------------------------------------------------------------------------------------
	SELECT *
	FROM cteFirstLevel
	UNION ALL
	SELECT *
	FROM cteOtherLevel	ORDER BY wAgentLevel
	-----------------------------------------------------------------------------------------------------
	DROP TABLE IF EXISTS #sTmpAgentlevelInfo;
	
	
	/*
		;WITH cteAgentList AS (
			/*取出所有下線*/
			SELECT al.wAgentCodeIn,		
					al.wLevel --層數		
			FROM RollsMary.dbo.fnGetLevelListWithFilter(NULL, @sYearMth, 'N', 'N', '', @sAgentCodeIn, 0, 'N') al
			WHERE al.wAgentCodeIn != @sAgentCodeIn
		
		), cteAgent AS(		
			SELECT											
					ma.wAgentCode_Display,
					ma.wCName,				
					ma.wAgentLevel,
					ma.wAgentCodeIn,
					ma.wTel
			FROM RollsMary.dbo.mAgent ma
			WHERE ma.wType = 'AGENT' AND ma.wStatus <> 'A'
		)
		--------------------------------------------------------------------------------
		/*Return Data*/
		SELECT 
			ctema.wAgentCode_Display AS 'wAgentCodeDisplay',	
			ctema.wCName, 		
			ctema.wAgentLevel, -- 該Agent在第幾層
			ctema.wAgentCodeIn		
			FROM cteagentlist ctelist
		JOIN  cteAgent ctema 
			ON ctema.wAgentCodeIn =ctelist.wAgentCodeIn
		ORDER BY ctema.wAgentLevel	
	*/

END




GO

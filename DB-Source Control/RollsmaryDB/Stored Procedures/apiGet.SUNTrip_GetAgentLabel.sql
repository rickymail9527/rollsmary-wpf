SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[SUNTrip_GetAgentLabel] 
	/*
	 EXEC [apiGet].[SUNTrip_GetAgentLabel] '1000049275'
	
	*/

	@pAgentCodeIn VARCHAR(14)
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @rtn TABLE
    (
      wAgentCodeIn VARCHAR(14),
      wLabel VARCHAR(30)
    )
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
    
	--CREATE TABLE #sMDAgentList(
	--    wAgentCodeIn VARCHAR(14),
	--	wLabel VARCHAR(30)
	--)

	


	;WITH cteInLine AS (
		SELECT ma.wAgentCodeIn
		FROM dbo.mAgent ma WITH (NOLOCK)
		INNER JOIN mAgentMD md WITH (NOLOCK)
		ON ma.wUpLvlAgentCodeIn = md.wAgentCodeIn
		AND md.wStatus = 'A'
		WHERE ma.wType IN ('AGENT', 'STORE')
			AND ma.wStatus = 'A'
			AND md.wType = 'INCLUDE_LINE'
	), cteExLine AS (
		SELECT ma.wAgentCodeIn
		FROM dbo.mAgent ma WITH (NOLOCK)
		INNER JOIN mAgentMD md WITH (NOLOCK)
		ON ma.wUpLvlAgentCodeIn = md.wAgentCodeIn
		AND md.wStatus = 'A'
		WHERE ma.wType IN ('AGENT', 'STORE')
			AND ma.wStatus = 'A'
			AND md.wType = 'EXCLUDE_LINE'
	), cteLine AS (
		SELECT il.wAgentCodeIn FROM cteInLine il
		LEFT JOIN cteExLine el
		ON il.wAgentCodeIn = el.wAgentCodeIn
		WHERE el.wAgentCodeIn IS NULL
	), cteInAgent AS (
		SELECT il.wAgentCodeIn FROM cteLine il
		UNION ALL
		SELECT ma.wAgentCodeIn
		FROM dbo.mAgent ma WITH (NOLOCK)
		INNER JOIN mAgentMD md WITH (NOLOCK)
		ON ma.wAgentCodeIn = md.wAgentCodeIn
		AND md.wStatus = 'A'
		WHERE ma.wType IN ('AGENT', 'STORE')
			AND ma.wStatus = 'A'
			AND md.wType = 'INCLUDE_AGENT'
	), cteInAgent_Group AS (
		SELECT il.wAgentCodeIn FROM cteInAgent il GROUP BY il.wAgentCodeIn
	), cteExAgent AS (
		SELECT ma.wAgentCodeIn
		FROM dbo.mAgent ma WITH (NOLOCK)
		INNER JOIN mAgentMD md WITH (NOLOCK)
		ON ma.wAgentCodeIn = md.wAgentCodeIn
		AND md.wStatus = 'A'
		WHERE ma.wType IN ('AGENT', 'STORE')
			AND ma.wStatus = 'A'
			AND md.wType = 'EXCLUDE_AGENT'
	), cteAgent AS (
		SELECT il.wAgentCodeIn FROM cteInAgent_Group il
		LEFT JOIN cteExAgent el
		ON il.wAgentCodeIn = el.wAgentCodeIn
		WHERE el.wAgentCodeIn IS NULL
	)	
	--INSERT INTO #sMDAgentList (wAgentCodeIn)
	--SELECT * FROM cteAgent
	--	WHERE @pAgentCodeIn = '' OR wAgentCodeIn = @pAgentCodeIn

	--MD客
	INSERT INTO @rtn
	SELECT ai.wAgentCodeIn,wLabel='MD_CLIENT'
	FROM cteAgent ai
	WHERE ai.wAgentCodeIn = @pAgentCodeIn OR ISNULL(@pAgentCodeIn,'') = ''

	INSERT INTO @rtn
	SELECT ma.wAgentCodeIn,	wLabel='PLAYER'
	FROM dbo.mAgent ma 
	WHERE (ma.wAgentCodeIn = @pAgentCodeIn OR ISNULL(@pAgentCodeIn,'') = '') AND ma.wAgentType='GAMBLERS'

	
	SELECT wAgentCodeIn,wLabel FROM @rtn

	
	END
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
Create PROCEDURE [spq].[GetDirectCreditAccAgentList]

	/*
		--全集團 直接授信戶口 連下線
		--EXEC dbo.GetDirectCreditAccAgentList @pAgentCodeIn = '', @pGetUpperAgent = 'Y'


		--AGENT 同線全線 直接授信戶口 連下線
		--EXEC dbo.GetDirectCreditAccAgentList @pAgentCodeIn = '1000010180', @pGetUpperAgent = 'Y'


		--AGENT 戶口 連下線
		--EXEC dbo.GetDirectCreditAccAgentList @pAgentCodeIn = '9000029263', @pGetUpperAgent = 'N'0
 	*/ 

	@pAgentCodeIn varchar(14),
	@pGetUpperAgent CHAR(1) = 'Y'

AS
BEGIN
	--------------------------------------------------------------------------------------
	DECLARE @sUpAgentCodeIn VARCHAR(14) = '',
			@sTopAgentLevel INT = 1;

	IF @pAgentCodeIn != '' BEGIN
		SELECT @sTopAgentLevel = 2 FROM dbo.mAgent ma 
		WHERE ma.wAgentCodeIn = @pAgentCodeIn AND ma.wAgentLevel != 1

		IF (@pGetUpperAgent = 'Y') BEGIN
			SELECT TOP 1 @sUpAgentCodeIn = wLvlAgentCodeIn FROM dbo.mAgentLevel 
			WHERE wAgentCodeIn = @pAgentCodeIn AND wAgentLevel = @sTopAgentLevel AND ISNULL(wExpireYearMth,'') = ''
		END 
		ELSE
		BEGIN
			SET @sUpAgentCodeIn = @pAgentCodeIn;
		END
	END	

	;WITH cteDirectLevel AS (
		SELECT 
			mal.wAgentCodeIn, 
			MAX(mal2.wAgentLevel) AS wDirectLevel
		FROM dbo.mAgentLevel mal 
		INNER JOIN dbo.mAgentLevel mal2
			ON mal.wAgentCodeIn = mal2.wAgentCodeIn
			AND ISNULL(mal2.wExpireYearMth,'') = ''
		INNER JOIN dbo.mAgent ma2 
			ON mal2.wLvlAgentCodeIn = ma2.wAgentCodeIn 		
			AND (ISNULL(ma2.wIsDirectCreditAcc,'N') = 'Y' OR ma2.wAgentLevel = 1)
		WHERE 
			(mal.wLvlAgentCodeIn = @sUpAgentCodeIn
			OR @sUpAgentCodeIn = '')
			AND mal.wExpireYearMth = ''
		GROUP BY mal.wAgentCodeIn			
	)
	
	SELECT 
		dl.wAgentCodeIn,
		mal.wLvlAgentCodeIn,
		mal.wAgentLevel
	FROM cteDirectLevel dl
	INNER JOIN mAgentLevel mal
		ON dl.wAgentCodeIn = mal.wAgentCodeIn		
		AND ISNULL(mal.wExpireYearMth,'') = ''
		AND
		((@pGetUpperAgent = 'Y' AND dl.wDirectLevel = mal.wAgentLevel)
		OR 
		(@pGetUpperAgent = 'N' AND (dl.wDirectLevel <= mal.wAgentLevel AND mal.wLvlAgentCodeIn = @sUpAgentCodeIn)
		))
	--------------------------------------------------------------------------------------
END







GO

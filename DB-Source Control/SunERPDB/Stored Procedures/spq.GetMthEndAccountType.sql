SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetMthEndAccountType]
(
	@pAgentCodeInJson nvarchar(max),
    @pActive BIT = NULL,
    @sCurDateTime DATETIME2 = NULL
)
AS
BEGIN
	

SELECT DISTINCT AgentCodeIn
INTO #sTmpAgentCodeInLst
FROM OPENJSON(@pAgentCodeInJson)
WITH(
	AgentCodeIn BIGINT '$.AgentCodeIn'
)
	
CREATE TABLE #sTmp_MthEndAgentAccountType(
	wAgentCodeIn VARCHAR(14),
	wAgentAccountType VARCHAR(10),
	wSnapShotAccountType VARCHAR(10),
	wLastUpdateAccountType VARCHAR(10),
	wMthEndAccountType VARCHAR(10)
)

CREATE INDEX index_AgentCodeIn ON #sTmp_MthEndAgentAccountType(wAgentCodeIn)
DECLARE @sCurPeriod VARCHAR(6),
        @sLastUpdateAccountTypeFromDateTime DATETIME2(7), 
        @sLastUpdateAccountTypeToDateTime DATETIME2(7),
        @sMainCompNo INT = 95

    IF @sCurDateTime IS NULL
        SET @sCurDateTime = dbo.fnUTC8Now();
        
	SELECT @sCurPeriod = CONCAT(msp.wYear,msp.wMonth), @sLastUpdateAccountTypeFromDateTime = msp.wStartDateTime, @sLastUpdateAccountTypeToDateTime=msp.wEndDateTime
	FROM RollsMary.dbo.mSettlePeriod msp
	WHERE msp.wCompNo = @sMainCompNo AND
			@sCurDateTime BETWEEN msp.wStartDateTime AND msp.wEndDateTime


	IF ((SELECT COUNT(*) FROM #sTmpAgentCodeInLst) > 0)
		INSERT INTO #sTmp_MthEndAgentAccountType(wAgentCodeIn,wAgentAccountType,wSnapShotAccountType,wLastUpdateAccountType,wMthEndAccountType)
		SELECT sal.wAgentCodeIn,sal.wAccountType,aats.AccountType,NULL,NULL
		FROM RollsMary.dbo.mAgent sal
		INNER JOIN #sTmpAgentCodeInLst tmpAgentCodes ON tmpAgentCodes.AgentCodeIn = sal.wAgentCodeIn
		LEFT JOIN SUNERP.dbo.AgentAccTypeSnapshot aats ON aats.AgentCodeIn = sal.wAgentCodeIn AND aats.YearMth = @sCurPeriod 
        WHERE sal.wType = 'AGENT' AND wIsShareGrp = '' AND wAgentLevel >= 3 AND ((@pActive IS NULL AND sal.wStatus IN ('A', 'I')) OR (@pActive = 1 AND sal.wStatus IN ('A')) OR (@pActive = 0 AND sal.wStatus IN ('I')))
	ELSE
		INSERT INTO #sTmp_MthEndAgentAccountType(wAgentCodeIn,wAgentAccountType,wSnapShotAccountType,wLastUpdateAccountType,wMthEndAccountType)
		SELECT sal.wAgentCodeIn,sal.wAccountType,aats.AccountType,NULL,NULL
		FROM RollsMary.dbo.mAgent sal
		LEFT JOIN SUNERP.dbo.AgentAccTypeSnapshot aats ON aats.AgentCodeIn = sal.wAgentCodeIn AND aats.YearMth = @sCurPeriod 
        WHERE sal.wType = 'AGENT' AND wIsShareGrp = '' AND wAgentLevel >= 3 AND ((@pActive IS NULL AND sal.wStatus IN ('A', 'I')) OR (@pActive = 1 AND sal.wStatus IN ('A')) OR (@pActive = 0 AND sal.wStatus IN ('I')))
        
	;WITH cteAgentAccountTypeV2 AS(
		SELECT taat.wAgentCodeIn,eaatt.wAccountTypeTo AS wAccountType,ROW_NUMBER() OVER(PARTITION BY taat.wAgentCodeIn ORDER BY eaatt.wUpdDt DESC) AS wRowNum
		FROM #sTmp_MthEndAgentAccountType taat
		INNER JOIN RollsMary.dbo.eAgentAccountTypeTranV2 eaatt ON eaatt.wAgentCodeIn = taat.wAgentCodeIn AND 
													              eaatt.wUpdDt >= @sLastUpdateAccountTypeFromDateTime AND 
																  eaatt.wUpdDt < @sLastUpdateAccountTypeToDateTime AND
																  (LEFT(eaatt.wAccountTypeTo,1) = LEFT(taat.wSnapShotAccountType,1)) AND
																  taat.wSnapShotAccountType IS NOT NULL
																  AND eaatt.wRecStatus = 'A' --2019-11-28 加上过滤wRecStatus = 'A'
	)


	UPDATE taat
	SET taat.wLastUpdateAccountType = caat.wAccountType
	FROM #sTmp_MthEndAgentAccountType taat
	INNER JOIN cteAgentAccountTypeV2 caat ON caat.wAgentCodeIn = taat.wAgentCodeIn AND caat.wRowNum = 1
	          
	UPDATE taat
	SET taat.wMthEndAccountType = IIF(taat.wAgentAccountType IN ('N01','S01','S02') OR taat.wSnapShotAccountType IS NULL,taat.wAgentAccountType,ISNULL(wLastUpdateAccountType,taat.wAgentAccountType))
	FROM #sTmp_MthEndAgentAccountType taat

	
	SELECT staat.wAgentCodeIn,
           staat.wAgentAccountType,
           staat.wSnapShotAccountType,
           staat.wLastUpdateAccountType,
           staat.wMthEndAccountType FROM #sTmp_MthEndAgentAccountType staat

	DROP TABLE IF EXISTS #sTmp_MthEndAgentAccountType
	DROP TABLE IF EXISTS #sTmpAgentCodeInLst
END
GO

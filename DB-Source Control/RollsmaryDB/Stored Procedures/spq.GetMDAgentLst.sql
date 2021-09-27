SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetMDAgentLst] (
	@pAgentCodeIn VARCHAR(14) = '',
	@pIncludeInactiveAccount VARCHAR(1)='N'
)
AS
BEGIN
	SET NOCOUNT ON;
	
        
    /* 
	   1. Get 哂所以包下線 agent Line ('INCLUDE_LINE')
	   2. 再Get 唔想包gei agent Line ('EXCLUDE_LINE')
	   3. List 1 入面 remove 走 List 2 不包gei AgentLine
	   4. 再加入想個別獨立 include gei agent ('INCLUDE_AGENT') at list 3 
	   5. 再remove走 想個別獨立 exclude gei agent ('EXCLUDE_AGENT') at list 4 
    */        
    ;WITH cteInLine AS (
	   SELECT ma.wAgentCodeIn, CASE WHEN md.wUpdDt > ISNULL(ma.wUpdDt,ma.wCreateDate) THEN md.wUpdDt ELSE ISNULL(ma.wUpdDt,ma.wCreateDate) END AS wUpdDt
	   FROM dbo.mAgent ma WITH (NOLOCK)
	   INNER JOIN mAgentMD md WITH (NOLOCK)
	   ON ma.wUpLvlAgentCodeIn = md.wAgentCodeIn
	   AND md.wStatus = 'A'
	   WHERE ma.wType = 'AGENT'
		  AND (ma.wStatus = 'A' OR 	(ma.wStatus IN('A','I')	AND @pIncludeInactiveAccount='Y'))
		  AND md.wType = 'INCLUDE_LINE'
    ), cteExLine AS (
	   SELECT ma.wAgentCodeIn
	   FROM dbo.mAgent ma WITH (NOLOCK)
	   INNER JOIN mAgentMD md WITH (NOLOCK)
	   ON ma.wUpLvlAgentCodeIn = md.wAgentCodeIn
	   AND md.wStatus = 'A'
	   WHERE ma.wType = 'AGENT'
		  AND (ma.wStatus = 'A' OR 	(ma.wStatus IN('A','I')	AND @pIncludeInactiveAccount='Y'))
		  AND md.wType = 'EXCLUDE_LINE'
    ), cteLine AS (
	   SELECT il.wAgentCodeIn, il.wUpdDt FROM cteInLine il
	   LEFT JOIN cteExLine el
	   ON il.wAgentCodeIn = el.wAgentCodeIn
	   WHERE el.wAgentCodeIn IS NULL
	), cteShareAgent AS (
		SELECT mab.wAgentCodeIn, ISNULL(ma.wUpdDt,ma.wCreateDate) AS wUpdDt
		FROM dbo.mAgentBal mab
		INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = mab.wAgentCodeIn
		WHERE (mab.wCapitalAmt > 0 OR mab.wForeignCapitalAmt > 0) AND ma.wStatus <> 'T'
		GROUP BY mab.wAgentCodeIn,ma.wUpdDt,ma.wCreateDate
    ), cteInAgent AS (
	   SELECT il.wAgentCodeIn, il.wUpdDt FROM cteLine il
	   UNION ALL
	   SELECT ma.wAgentCodeIn, CASE WHEN md.wUpdDt > ISNULL(ma.wUpdDt,ma.wCreateDate) THEN md.wUpdDt ELSE ISNULL(ma.wUpdDt,ma.wCreateDate) END AS wUpdDt
	   FROM dbo.mAgent ma WITH (NOLOCK)
	   INNER JOIN mAgentMD md WITH (NOLOCK)
	   ON ma.wAgentCodeIn = md.wAgentCodeIn
	   AND md.wStatus = 'A'
	   WHERE ma.wType = 'AGENT'
		  AND (ma.wStatus = 'A' OR 	(ma.wStatus IN('A','I')	AND @pIncludeInactiveAccount='Y'))
		  AND md.wType = 'INCLUDE_AGENT'
	   UNION ALL
	   SELECT csa.wAgentCodeIn, csa.wUpdDt FROM cteShareAgent csa
    ), cteInAgent_Group AS (
	   SELECT il.wAgentCodeIn, MAX(il.wUpdDt) AS wUpdDt FROM cteInAgent il GROUP BY il.wAgentCodeIn
	), cteExAgent AS (
	   SELECT ma.wAgentCodeIn
	   FROM dbo.mAgent ma WITH (NOLOCK)
	   INNER JOIN mAgentMD md WITH (NOLOCK)
	   ON ma.wAgentCodeIn = md.wAgentCodeIn
	   AND md.wStatus = 'A'
	   WHERE ma.wType = 'AGENT'
		  AND (ma.wStatus = 'A' OR 	(ma.wStatus IN('A','I')	AND @pIncludeInactiveAccount='Y'))
		  AND md.wType = 'EXCLUDE_AGENT'
    ), cteAgent AS (
	   SELECT il.wAgentCodeIn, il.wUpdDt FROM cteInAgent_Group il
	   LEFT JOIN cteExAgent el
	   ON il.wAgentCodeIn = el.wAgentCodeIn
	   WHERE el.wAgentCodeIn IS NULL
    )	
    SELECT * FROM cteAgent ca WHERE @pAgentCodeIn = '' OR ca.wAgentCodeIn = @pAgentCodeIn 


END

GO

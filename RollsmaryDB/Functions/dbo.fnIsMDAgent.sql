SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[fnIsMDAgent]
(
/* check agent 是否是市場部的, 
  copy from [dbo].[fnGetMDAgentLst], 用于Get所有市場部的Agent,
  **修改時兩個fuction都要修改**
	SELECT [dbo].[fnIsMDAgent]('1000011207') AS wIsMdAgent
	SELECT [dbo].[fnIsMDAgent]('1000010017') AS wIsMdAgent
*/
  @pAgentCodeIn VARCHAR(14)
)
RETURNS INT --1:市場部的,  0:不是市場部的
AS
BEGIN
	DECLARE @dRtn AS INT = 0;


		;WITH cteInLine AS (
			SELECT ma.wAgentCodeIn, CASE WHEN md.wUpdDt > ISNULL(ma.wUpdDt,ma.wCreateDate) THEN md.wUpdDt ELSE ISNULL(ma.wUpdDt,ma.wCreateDate) END AS wUpdDt
			FROM dbo.mAgent ma
			INNER JOIN mAgentMD md
			ON ma.wUpLvlAgentCodeIn = md.wAgentCodeIn
			AND md.wStatus = 'A'
			WHERE ma.wType = 'AGENT'
				AND ma.wStatus = 'A'
				AND md.wType = 'INCLUDE_LINE'
		), cteExLine AS (
			SELECT ma.wAgentCodeIn
			FROM dbo.mAgent ma
			INNER JOIN mAgentMD md
			ON ma.wUpLvlAgentCodeIn = md.wAgentCodeIn
			AND md.wStatus = 'A'
			WHERE ma.wType = 'AGENT'
				AND ma.wStatus = 'A'
				AND md.wType = 'EXCLUDE_LINE'
		), cteLine AS (
			SELECT il.wAgentCodeIn, il.wUpdDt FROM cteInLine il
			LEFT JOIN cteExLine el
			ON il.wAgentCodeIn = el.wAgentCodeIn
			WHERE el.wAgentCodeIn IS NULL
		), cteInAgent AS (
			SELECT il.wAgentCodeIn, il.wUpdDt FROM cteLine il
			UNION ALL
			SELECT ma.wAgentCodeIn, CASE WHEN md.wUpdDt > ISNULL(ma.wUpdDt,ma.wCreateDate) THEN md.wUpdDt ELSE ISNULL(ma.wUpdDt,ma.wCreateDate) END AS wUpdDt
			FROM dbo.mAgent ma
			INNER JOIN mAgentMD md
			ON ma.wAgentCodeIn = md.wAgentCodeIn
			AND md.wStatus = 'A'
			WHERE ma.wType = 'AGENT'
				AND ma.wStatus = 'A'
				AND md.wType = 'INCLUDE_AGENT'
		), cteInAgent_Group AS (
			SELECT il.wAgentCodeIn, MAX(il.wUpdDt) AS wUpdDt FROM cteInAgent il GROUP BY il.wAgentCodeIn
		), cteExAgent AS (
			SELECT ma.wAgentCodeIn
			FROM dbo.mAgent ma
			INNER JOIN mAgentMD md
			ON ma.wAgentCodeIn = md.wAgentCodeIn
			AND md.wStatus = 'A'
			WHERE ma.wType = 'AGENT'
				AND ma.wStatus = 'A'
				AND md.wType = 'EXCLUDE_AGENT'
		), cteAgent AS (
			SELECT il.wAgentCodeIn, il.wUpdDt FROM cteInAgent_Group il
			LEFT JOIN cteExAgent el
			ON il.wAgentCodeIn = el.wAgentCodeIn
			WHERE el.wAgentCodeIn IS NULL 
		)	
		SELECT TOP 1 @dRtn = 1
			FROM cteAgent	
			WHERE wAgentCodeIn = @pAgentCodeIn;

	RETURN @dRtn;
END
GO

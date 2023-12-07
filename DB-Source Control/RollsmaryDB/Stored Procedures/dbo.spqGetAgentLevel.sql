SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spqGetAgentLevel]
(
    @pAgentCodeIn			VARCHAR(14),
    @pIsShowAllLevel		varchar(1)
)
AS
BEGIN

	;WITH   g AS(
		SELECT *,0 AS wLevel FROM dbo.mAgentLevel s
		WHERE s.wExpireYearMth = '' AND s.wLvlAgentCodeIn = @pAgentCodeIn 
		UNION all
		SELECT t.*,(g.wLevel+1) as wLevel
		FROM dbo.mAgentLevel t INNER JOIN g ON g.wAgentCodeIn= t.wLvlAgentCodeIn 
		WHERE t.wExpireYearMth = '' AND (t.wAgentCodeIn !=t.wLvlAgentCodeIn AND @pIsShowAllLevel = 'Y')

	)
	SELECT  g.*,a.wCName,a.wAgentCode FROM g 
	INNER JOIN dbo.mAgent a ON g.wAgentCodeIn = a.wAgentCodeIn
	OPTION (MAXRECURSION 0)

END




GO

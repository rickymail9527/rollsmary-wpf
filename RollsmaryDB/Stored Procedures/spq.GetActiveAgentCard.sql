SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetActiveAgentCard]
AS
BEGIN
	SET NOCOUNT ON;	 
	--SELECT ac.* FROM vwAgentCard ac
	--INNER JOIN mAgent a ON ac.wAgentCodeIn = A.wAgentCodeIn AND AC.wStatus = 'A' AND A.wStatus = 'A'

	SELECT	ac.RowID,a.wAgentCode,ac.wCardNo,a.wAgentCode_Old AS wAgentCodeOld,a.wLineGrp,lu.wTitle as wCardType
	FROM
		mAgentCard ac
	LEFT JOIN
		mAgent a ON a.wAgentCodeIn = ac.wAgentCodeIn
	LEFT JOIN
		mLookup lu WITH (NOLOCK) ON lu.wType = 'CardType' AND lu.wCode = ac.wType
	INNER JOIN mAgent aa ON ac.wAgentCodeIn = aa.wAgentCodeIn AND AC.wStatus = 'A' AND aa.wStatus = 'A' 
END
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE VIEW [dbo].[CRM_vwAgentLevel]
AS

SELECT 
  	a.wAgentCode, al.wAgentLevel, aa.wAgentCode AS wLvlAgentCode
FROM
	mAgentLevel al
INNER JOIN
	CRM_vwAgent a ON al.wAgentCodeIn = a.wAgentCodeIn
LEFT JOIN
	mAgent aa ON al.wLvlAgentCodeIn = aa.wAgentCodeIn
WHERE
	al.wExpireYearMth = ''




GO
